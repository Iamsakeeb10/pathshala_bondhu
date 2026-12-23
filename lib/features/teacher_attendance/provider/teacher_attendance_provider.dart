import 'package:flutter/material.dart';
import '../data/models/teacher_attendance_models.dart';
import '../data/services/teacher_attendance_service.dart';

class TeacherAttendanceProvider extends ChangeNotifier {
  final TeacherAttendanceService _service;

  bool _isLoadingClasses = false;
  bool _isLoadingSheet = false;
  bool _sheetInitialized = false;
  String? _errorMessage;
  String? _sheetErrorMessage;
  String? _historyErrorMessage;

  List<TeacherClass> _classes = [];
  List<TeacherAcademicSession> _sessions = [];

  TeacherClass? _selectedClass;
  TeacherAcademicSession? _selectedSession;

  List<TeacherStudent> _students = [];
  Map<int, String> _attendanceMap = {};
  Map<int, String> _remarksMap = {};
  bool _isSubmitting = false;
  bool _isAlreadySubmitted = false;

  List<AttendanceHistoryRecord> _historyRecords = [];
  DateTime _selectedHistoryDate = DateTime.now();
  bool _isLoadingHistory = false;
  bool _historyInitialized = false;

  TeacherAttendanceProvider() : _service = TeacherAttendanceService();

  /// Classes/sessions loading. Kept as [isLoading] for existing class-tab call sites.
  bool get isLoading => _isLoadingClasses;
  bool get isLoadingClasses => _isLoadingClasses;
  bool get isLoadingSheet => _isLoadingSheet;
  bool get isSheetInitialized => _sheetInitialized;
  String? get errorMessage => _errorMessage;
  String? get sheetErrorMessage => _sheetErrorMessage ?? _errorMessage;
  String? get historyErrorMessage => _historyErrorMessage;
  List<TeacherClass> get classes => _classes;
  List<TeacherAcademicSession> get sessions => _sessions;
  TeacherClass? get selectedClass => _selectedClass;
  TeacherAcademicSession? get selectedSession => _selectedSession;

  List<TeacherStudent> get students => _students;
  Map<int, String> get attendanceMap => _attendanceMap;
  Map<int, String> get remarksMap => _remarksMap;
  bool get isSubmitting => _isSubmitting;

  List<AttendanceHistoryRecord> get historyRecords => _historyRecords;
  DateTime get selectedHistoryDate => _selectedHistoryDate;
  bool get isLoadingHistory => _isLoadingHistory;
  bool get isHistoryInitialized => _historyInitialized;
  bool get isAlreadySubmitted => _isAlreadySubmitted;

  /// Fetch initial data (classes and sessions)
  Future<void> fetchInitialData({bool force = false}) async {
    if (!force && _classes.isNotEmpty && _sessions.isNotEmpty) return;

    _isLoadingClasses = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _service.getClasses(),
        _service.getAcademicSessions(),
      ]);

      _classes = results[0] as List<TeacherClass>;
      _sessions = results[1] as List<TeacherAcademicSession>;

      try {
        _selectedSession = _sessions.firstWhere((s) => s.isCurrent == '1');
      } catch (_) {
        if (_sessions.isNotEmpty) _selectedSession = _sessions.first;
      }

      _isLoadingClasses = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoadingClasses = false;
      notifyListeners();
    }
  }

  void selectClass(TeacherClass cls) {
    _selectedClass = cls;
    notifyListeners();
  }

  void selectSession(TeacherAcademicSession session) {
    _selectedSession = session;
    notifyListeners();
  }

  /// Initialize attendance screen data
  Future<void> initializeAttendanceScreen(int classId, int sessionId) async {
    _isLoadingSheet = true;
    _sheetInitialized = false;
    _sheetErrorMessage = null;
    if (_students.isEmpty) {
      _attendanceMap.clear();
      _remarksMap.clear();
    }
    _isAlreadySubmitted = false;
    notifyListeners();

    try {
      if (_classes.isEmpty || _sessions.isEmpty) {
        await fetchInitialData();
      }

      try {
        _selectedClass = _classes.firstWhere((c) => c.id == classId);
      } catch (_) {
        _selectedClass = _classes.isNotEmpty ? _classes.first : null;
      }

      try {
        _selectedSession = _sessions.firstWhere((s) => s.id == sessionId);
      } catch (_) {
        _selectedSession = _sessions.isNotEmpty ? _sessions.first : null;
      }

      if (_selectedClass == null || _selectedSession == null) {
        _sheetErrorMessage =
            _errorMessage ?? 'Could not load class or session details.';
        _isLoadingSheet = false;
        _sheetInitialized = true;
        notifyListeners();
        return;
      }

      final today = DateTime.now();
      final todayStr = today.toIso8601String().split('T')[0];

      List<AttendanceHistoryRecord> existingRecords = const [];
      try {
        existingRecords = await _service.getAttendanceHistory(
          classId: classId,
          academicSessionId: sessionId,
          date: todayStr,
        );
      } catch (_) {
        existingRecords = const [];
      }

      _students = await _service.getStudents(
        classId: classId,
        academicSessionId: sessionId,
      );

      _attendanceMap.clear();
      _remarksMap.clear();
      final existingByStudent = <int, AttendanceHistoryRecord>{
        for (final record in existingRecords) record.student.id: record,
      };
      for (final student in _students) {
        final existing = existingByStudent[student.id];
        _attendanceMap[student.id] = existing?.status ?? 'present';
        final remarks = existing?.remarks?.trim() ?? '';
        if (remarks.isNotEmpty) _remarksMap[student.id] = remarks;
      }
      _isAlreadySubmitted = existingRecords.isNotEmpty;

      _isLoadingSheet = false;
      _sheetInitialized = true;
      notifyListeners();
    } catch (e) {
      _sheetErrorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoadingSheet = false;
      _sheetInitialized = true;
      notifyListeners();
    }
  }

  void markStudent(int studentId, String status) {
    _attendanceMap[studentId] = status;
    if (status == 'present') {
      _remarksMap.remove(studentId);
    }
    notifyListeners();
  }

  void setRemarks(int studentId, String? remarks) {
    if (remarks != null && remarks.trim().isNotEmpty) {
      _remarksMap[studentId] = remarks.trim();
    } else {
      _remarksMap.remove(studentId);
    }
    notifyListeners();
  }

  String? getRemarks(int studentId) {
    return _remarksMap[studentId];
  }

  void markAll(String status) {
    for (var student in _students) {
      _attendanceMap[student.id] = status;
    }
    if (status == 'present') {
      _remarksMap.clear();
    }
    notifyListeners();
  }

  Future<bool> submitAttendance(String date) async {
    if (_selectedClass == null || _selectedSession == null) {
      _sheetErrorMessage =
          _errorMessage ?? 'Could not load class or session details.';
      notifyListeners();
      return false;
    }

    _isSubmitting = true;
    notifyListeners();

    try {
      final entries = _attendanceMap.entries.map((e) {
        return AttendanceSubmissionEntry(
          studentId: e.key,
          status: e.value,
          remarks: _remarksMap[e.key],
        );
      }).toList();

      final payload = AttendanceSubmissionPayload(
        classId: _selectedClass!.id,
        academicSessionId: _selectedSession!.id,
        date: date,
        attendances: entries,
      );

      await _service.submitAttendance(payload);

      _isAlreadySubmitted = true;
      _isSubmitting = false;
      notifyListeners();
      return true;
    } catch (e) {
      _sheetErrorMessage = e.toString().replaceAll('Exception: ', '');
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> fetchHistory(DateTime date) async {
    if (_selectedClass == null || _selectedSession == null) {
      _isLoadingHistory = false;
      _historyInitialized = true;
      notifyListeners();
      return;
    }

    _selectedHistoryDate = date;
    _isLoadingHistory = true;
    _historyErrorMessage = null;
    notifyListeners();

    try {
      final dateStr = date.toIso8601String().split('T')[0];
      _historyRecords = await _service.getAttendanceHistory(
        classId: _selectedClass!.id,
        academicSessionId: _selectedSession!.id,
        date: dateStr,
      );

      _isLoadingHistory = false;
      _historyInitialized = true;
      notifyListeners();
    } catch (e) {
      _historyErrorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoadingHistory = false;
      _historyInitialized = true;
      notifyListeners();
    }
  }

  void reset() {
    _isLoadingClasses = false;
    _isLoadingSheet = false;
    _sheetInitialized = false;
    _errorMessage = null;
    _sheetErrorMessage = null;
    _historyErrorMessage = null;
    _classes = [];
    _sessions = [];
    _selectedClass = null;
    _selectedSession = null;
    _students = [];
    _attendanceMap = {};
    _remarksMap = {};
    _isSubmitting = false;
    _isAlreadySubmitted = false;
    _historyRecords = [];
    _selectedHistoryDate = DateTime.now();
    _isLoadingHistory = false;
    _historyInitialized = false;
    notifyListeners();
  }
}
