import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../data/services/admin_attendance_service.dart';
import '../models/admin_daily_work.dart';
import '../models/admin_form_models.dart';
import '../presentation/widgets/admin_daily_widgets.dart';

/// Marks attendance for one class/batch or for teachers on one day.
class AdminAttendanceSheetProvider extends ChangeNotifier {
  final AdminAttendanceService service;
  final bool teacher;

  AdminAttendanceSheetProvider({required this.service, required this.teacher});

  List<AdminOption> classes = const [];
  String? classesError;
  bool classesLoading = false;

  String? classId;
  String? sectionId;
  List<AdminOption> sections = const [];
  DateTime date = DateTime.now();

  List<AdminAttendanceEntry> entries = const [];
  Map<String, String> _initial = const {};

  /// True when the loaded sheet already has attendance saved for this day.
  bool alreadyTaken = false;
  bool isLoading = false;
  bool isInitialized = false;
  bool isForbidden = false;
  String? errorMessage;
  bool isSaving = false;
  String? saveError;
  bool saveUncertain = false;
  Map<String, List<String>> fieldErrors = const {};
  int _generation = 0;
  bool _disposed = false;

  bool get hasData =>
      isInitialized && errorMessage == null || entries.isNotEmpty;

  bool get isDirty {
    for (final entry in entries) {
      if (_snapshot(entry) != (_initial[entry.personId] ?? '')) return true;
    }
    return false;
  }

  static String _snapshot(AdminAttendanceEntry entry) =>
      '${entry.status}|${entry.remarks ?? ''}|${entry.checkIn ?? ''}|${entry.checkOut ?? ''}';

  static bool _wasSaved(AdminAttendanceEntry entry) {
    final status = entry.status.trim().toLowerCase();
    if (status.isNotEmpty && status != 'none') return true;
    if ((entry.attendanceId ?? '').isNotEmpty) return true;
    final markedAt = entry.raw['marked_at'];
    if (markedAt != null && markedAt.toString().trim().isNotEmpty) return true;
    final nested = entry.raw['attendance'];
    if (nested is Map) {
      final nestedStatus = (nested['status'] ?? '')
          .toString()
          .trim()
          .toLowerCase();
      if (nestedStatus.isNotEmpty && nestedStatus != 'none') return true;
      if (nested['id'] != null) return true;
    }
    return false;
  }

  String get isoDate {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> loadClasses() async {
    if (teacher) return;
    classesLoading = true;
    classesError = null;
    _notify();
    try {
      classes = await service.getClasses();
      if (classId == null && classes.isNotEmpty) {
        classId = classes.first.id;
      }
    } on ApiException catch (error) {
      classesError = error.message;
    } catch (_) {
      classesError = AdminApiHelperFallback.unexpected.message;
    }
    classesLoading = false;
    _notify();
  }

  Future<void> loadSheet() async {
    if (!teacher && (classId == null || classId!.isEmpty)) {
      entries = const [];
      isInitialized = true;
      isLoading = false;
      errorMessage = null;
      _notify();
      return;
    }
    final generation = ++_generation;
    final keep = entries.isNotEmpty;
    isLoading = true;
    if (!keep) errorMessage = null;
    _notify();
    try {
      final sheet = teacher
          ? await service.getTeacherSheet(date: isoDate)
          : await service.getStudentSheet(
              classId: classId!,
              date: isoDate,
              sectionId: sectionId,
            );
      if (generation != _generation) return;
      alreadyTaken = sheet.entries.any(_wasSaved);
      entries = [
        for (final entry in sheet.entries)
          // Student sheets start as Present. Teacher sheets keep unmarked
          // teachers blank so saving one teacher does not save the others.
          !teacher && entry.status.trim().isEmpty
              ? entry.copyWith(status: 'present')
              : entry,
      ];
      if (!teacher) {
        sections = sheet.sections;
        if (sectionId == null && sheet.sectionId != null) {
          sectionId = sheet.sectionId;
        }
        if (sectionId == null && sections.length == 1) {
          sectionId = sections.first.id;
        }
        if (classes.isEmpty && sheet.classes.isNotEmpty) {
          classes = sheet.classes;
        }
      }
      _initial = {
        for (final entry in entries) entry.personId: _snapshot(entry),
      };
      isLoading = false;
      isInitialized = true;
      isForbidden = false;
      errorMessage = null;
      saveError = null;
      saveUncertain = false;
      fieldErrors = const {};
      _notify();
    } catch (error) {
      if (generation != _generation) return;
      final apiError = error is ApiException
          ? error
          : AdminApiHelperFallback.unexpected;
      isLoading = false;
      isInitialized = true;
      isForbidden = apiError.isForbidden;
      errorMessage = apiError.message;
      if (!keep || apiError.isForbidden) {
        if (apiError.isForbidden || !keep) {
          if (!keep) entries = const [];
        }
      }
      _notify();
    }
  }

  void updateEntry(
    String personId,
    AdminAttendanceEntry Function(AdminAttendanceEntry) change,
  ) {
    entries = [
      for (final entry in entries)
        entry.personId == personId ? change(entry) : entry,
    ];
    _notify();
  }

  void markAll(String status) {
    entries = [for (final entry in entries) entry.copyWith(status: status)];
    _notify();
  }

  void acceptSaved() {
    _initial = {for (final entry in entries) entry.personId: _snapshot(entry)};
    _notify();
  }

  /// Teacher rows that have a status, a time, or a remark.
  ///
  /// Unmarked teachers are left out so they are not stored as present.
  List<AdminAttendanceEntry> get teacherEntriesToSave => [
    for (final entry in entries)
      if (_teacherEntryMarked(entry))
        entry.status.trim().isEmpty ? entry.copyWith(status: 'present') : entry,
  ];

  static bool _teacherEntryMarked(AdminAttendanceEntry entry) {
    if (entry.status.trim().isNotEmpty) return true;
    if ((entry.checkIn ?? '').trim().isNotEmpty) return true;
    if ((entry.checkOut ?? '').trim().isNotEmpty) return true;
    if ((entry.remarks ?? '').trim().isNotEmpty) return true;
    return false;
  }

  List<AdminAttendanceEntry> get absentEntries => entries
      .where((entry) => entry.status == 'absent')
      .toList(growable: false);

  Future<AdminWriteOutcome> save() async {
    if (isSaving) {
      return const AdminWriteOutcome(success: false);
    }
    if (entries.isEmpty) {
      return const AdminWriteOutcome(success: false);
    }
    final toSave = teacher ? teacherEntriesToSave : entries;
    if (toSave.isEmpty) {
      return const AdminWriteOutcome(success: false);
    }
    isSaving = true;
    saveError = null;
    saveUncertain = false;
    fieldErrors = const {};
    _notify();
    try {
      final result = teacher
          ? await service.saveTeacherSheet(date: isoDate, entries: toSave)
          : await service.saveStudentSheet(
              classId: classId!,
              date: isoDate,
              sectionId: sectionId,
              entries: entries,
            );
      isSaving = false;
      alreadyTaken = true;
      acceptSaved();
      return AdminWriteOutcome(success: true, message: result.message);
    } on ApiException catch (error) {
      isSaving = false;
      saveError = error.message;
      saveUncertain = error.isNetwork || error.isTimeout;
      fieldErrors = error.fieldErrors;
      _notify();
      return AdminWriteOutcome.failure(error);
    } catch (_) {
      isSaving = false;
      saveError = AdminApiHelperFallback.unexpected.message;
      _notify();
      return AdminWriteOutcome.failure(AdminApiHelperFallback.unexpected);
    }
  }
}

class AdminAttendanceRecordsProvider extends ChangeNotifier {
  final AdminAttendanceService service;
  final bool teacher;

  AdminAttendanceRecordsProvider({
    required this.service,
    required this.teacher,
    this.classId,
    this.studentId,
    this.dateFilter,
  });

  String? classId;
  String? studentId;
  String? dateFilter;

  List<AdminAttendanceEntry> items = const [];
  List<AdminOption> classes = const [];
  bool isLoading = false;
  bool isLoadingMore = false;
  bool isInitialized = false;
  bool isForbidden = false;
  String? errorMessage;
  String? loadMoreError;
  bool hasMore = false;
  int page = 1;
  int _generation = 0;
  bool _disposed = false;

  bool get hasData => items.isNotEmpty;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> loadClasses() async {
    if (teacher) return;
    try {
      classes = await service.getClasses();
      _notify();
    } catch (_) {
      // Class filters can still use classes found in the records.
    }
  }

  List<AdminAttendanceEntry> get visibleItems {
    return items
        .where((item) {
          if (!teacher &&
              (classId ?? '').isNotEmpty &&
              (item.classId ?? '').isNotEmpty &&
              item.classId != classId) {
            return false;
          }
          if ((studentId ?? '').isNotEmpty &&
              item.personId.isNotEmpty &&
              item.personId != studentId) {
            return false;
          }
          if ((dateFilter ?? '').isNotEmpty &&
              (item.date ?? '').isNotEmpty &&
              !item.date!.startsWith(dateFilter!)) {
            return false;
          }
          return true;
        })
        .toList(growable: false);
  }

  Future<void> load({bool more = false}) async {
    if (more && (isLoading || isLoadingMore || !hasMore)) return;
    final generation = more ? _generation : ++_generation;
    final target = more ? page + 1 : 1;
    if (more) {
      isLoadingMore = true;
      loadMoreError = null;
    } else {
      isLoading = true;
      if (items.isEmpty) errorMessage = null;
    }
    _notify();
    try {
      final result = teacher
          ? await service.getTeacherRecords(date: dateFilter, page: target)
          : await service.getStudentRecords(
              classId: classId,
              date: dateFilter,
              studentId: studentId,
              page: target,
            );
      if (generation != _generation) return;
      if (more) {
        final ids = items.map((item) => item.id).toSet();
        items = [
          ...items,
          ...result.items.where((item) => item.id.isEmpty || ids.add(item.id)),
        ];
      } else {
        items = result.items;
      }
      page = result.info.page;
      hasMore = result.info.hasMore;
      isLoading = false;
      isLoadingMore = false;
      isInitialized = true;
      isForbidden = false;
      errorMessage = null;
      loadMoreError = null;
      _notify();
    } catch (error) {
      if (generation != _generation) return;
      final apiError = error is ApiException
          ? error
          : AdminApiHelperFallback.unexpected;
      isLoading = false;
      isLoadingMore = false;
      isInitialized = true;
      if (more) {
        loadMoreError = apiError.message;
      } else {
        errorMessage = apiError.message;
        isForbidden = apiError.isForbidden;
        if (items.isEmpty || apiError.isForbidden) {
          if (apiError.isForbidden) items = const [];
        }
      }
      _notify();
    }
  }
}

class AdminAttendanceReportProvider extends ChangeNotifier {
  final AdminAttendanceService service;
  final bool teacher;

  AdminAttendanceReportProvider({required this.service, required this.teacher});

  List<AdminOption> classes = const [];
  String? classId;
  int month = DateTime.now().month;
  int year = DateTime.now().year;
  List<AdminReportRow> rows = const [];
  bool isLoading = false;
  bool isInitialized = false;
  bool isForbidden = false;
  String? errorMessage;
  String? classesError;
  int _generation = 0;
  bool _disposed = false;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> loadClasses() async {
    if (teacher) return;
    try {
      classes = await service.getClasses();
      classesError = null;
      if (classId == null && classes.isNotEmpty) classId = classes.first.id;
    } on ApiException catch (error) {
      classesError = error.message;
    } catch (_) {
      classesError = AdminApiHelperFallback.unexpected.message;
    }
    _notify();
  }

  Future<void> load() async {
    if (!teacher && (classId ?? '').isEmpty) {
      rows = const [];
      isInitialized = true;
      _notify();
      return;
    }
    final generation = ++_generation;
    isLoading = true;
    _notify();
    try {
      final result = teacher
          ? await service.getTeacherMonthlyReport(month: month, year: year)
          : await service.getStudentMonthlyReport(
              classId: classId!,
              month: month,
              year: year,
            );
      if (generation != _generation) return;
      rows = result;
      isLoading = false;
      isInitialized = true;
      isForbidden = false;
      errorMessage = null;
      _notify();
    } catch (error) {
      if (generation != _generation) return;
      final apiError = error is ApiException
          ? error
          : AdminApiHelperFallback.unexpected;
      final keep = rows.isNotEmpty && !apiError.isForbidden;
      isLoading = false;
      isInitialized = true;
      isForbidden = apiError.isForbidden;
      errorMessage = apiError.message;
      if (!keep) rows = const [];
      _notify();
    }
  }
}
