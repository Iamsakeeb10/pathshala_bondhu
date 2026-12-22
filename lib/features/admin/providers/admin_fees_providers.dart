import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../data/services/admin_fees_service.dart';
import '../models/admin_fees.dart';
import '../models/admin_form_models.dart';

ApiException _unexpectedError() => const ApiException(
  kind: ApiErrorKind.unknown,
  message: 'Something went wrong. Please try again.',
);

class AdminMonthlyFeesProvider extends ChangeNotifier {
  final AdminFeesService _service;

  final List<AdminMonthlyFee> _fees = [];
  List<AdminOption> _classes = const [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isInitialized = false;
  bool _isForbidden = false;
  String? _errorMessage;
  String _search = '';
  String? _classId;
  String? _month;
  int? _year;
  String? _status;
  int _page = 1;
  int? _total;
  bool _hasMore = false;
  int _generation = 0;

  AdminMonthlyFeesProvider({AdminFeesService? service})
    : _service = service ?? AdminFeesService();

  List<AdminMonthlyFee> get fees => List.unmodifiable(_fees);
  List<AdminOption> get classes => _classes;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isInitialized => _isInitialized;
  bool get isForbidden => _isForbidden;
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;
  String get search => _search;
  String? get classId => _classId;
  String? get month => _month;
  int? get year => _year;
  String? get status => _status;
  int? get total => _total;
  bool get hasMore => _hasMore;
  bool get isEmpty => _fees.isEmpty;

  Future<void> initialize() {
    if (_isInitialized || _isLoading) return Future.value();
    return refresh();
  }

  Future<void> refresh() => _load(refresh: true);

  Future<void> retry() => _load(refresh: true);

  Future<void> loadMore() {
    if (_isLoading || _isLoadingMore || !_hasMore) return Future.value();
    return _load(loadMore: true);
  }

  Future<void> loadClasses() async {
    try {
      final options = await _service.getMonthlyFeeCreateOptions();
      if (options.classes.isNotEmpty) {
        _classes = options.classes;
        notifyListeners();
        return;
      }
    } catch (_) {}
    try {
      final amounts = await _service.getMonthlyFeeAmounts();
      final seen = <String>{};
      final classes = <AdminOption>[];
      for (final item in amounts) {
        final id = item.classId?.trim() ?? '';
        if (id.isEmpty || !seen.add(id)) continue;
        classes.add(
          AdminOption(
            id: id,
            label: (item.className ?? '').trim().isEmpty
                ? id
                : item.className!.trim(),
          ),
        );
      }
      if (classes.isNotEmpty) {
        _classes = classes;
        notifyListeners();
      }
    } catch (_) {}
  }

  void setSearch(String value) {
    final next = value.trim();
    if (next == _search) return;
    _search = next;
    refresh();
  }

  Future<void> setClassFilter(String? value) async {
    final next = (value == null || value.isEmpty) ? null : value;
    if (next == _classId) return;
    _classId = next;
    await refresh();
  }

  Future<void> setStatusFilter(String? value) async {
    final next = (value == null || value.isEmpty) ? null : value;
    if (next == _status) return;
    _status = next;
    await refresh();
  }

  Future<void> setMonthFilter(String? value) async {
    final next = (value == null || value.isEmpty) ? null : value;
    if (next == _month) return;
    _month = next;
    await refresh();
  }

  Future<void> setYearFilter(int? value) async {
    if (value == _year) return;
    _year = value;
    await refresh();
  }

  Future<void> updateFilters({
    String? classId,
    String? status,
    String? month,
    int? year,
  }) {
    final nextClass = (classId == null || classId.trim().isEmpty)
        ? null
        : classId.trim();
    final nextStatus = (status == null || status.trim().isEmpty)
        ? null
        : status.trim();
    final nextMonth = (month == null || month.trim().isEmpty)
        ? null
        : month.trim();
    if (nextClass == _classId &&
        nextStatus == _status &&
        nextMonth == _month &&
        year == _year) {
      return Future.value();
    }
    _classId = nextClass;
    _status = nextStatus;
    _month = nextMonth;
    _year = year;
    return refresh();
  }

  Future<void> clearFilters() async {
    if (_classId == null &&
        _status == null &&
        _month == null &&
        _year == null &&
        _search.isEmpty) {
      return;
    }
    _classId = null;
    _status = null;
    _month = null;
    _year = null;
    _search = '';
    await refresh();
  }

  bool _reloadPending = false;

  Future<void> _load({bool refresh = false, bool loadMore = false}) async {
    if (_isLoading || _isLoadingMore) {
      if (!loadMore) {
        _reloadPending = true;
        _generation++;
      }
      return;
    }
    final targetPage = loadMore ? _page + 1 : 1;
    _isLoading = !loadMore;
    _isLoadingMore = loadMore;
    _errorMessage = null;
    if (refresh) _isForbidden = false;
    final generation = ++_generation;
    notifyListeners();
    try {
      final page = await _service.getMonthlyFees(
        classId: _classId,
        month: _month,
        year: _year,
        status: _status,
        search: _search,
        page: targetPage,
      );
      if (generation != _generation) {
        await _finishStaleLoad();
        return;
      }
      if (loadMore) {
        final existing = _fees.map((item) => item.id).toSet();
        _fees.addAll(page.items.where((item) => existing.add(item.id)));
      } else {
        _fees
          ..clear()
          ..addAll(page.items);
      }
      _page = page.page;
      _total = page.total ?? _fees.length;
      _hasMore = page.hasMore;
      _isLoading = false;
      _isLoadingMore = false;
      _isInitialized = true;
      _isForbidden = false;
      notifyListeners();
    } on ApiException catch (error) {
      if (generation != _generation) {
        await _finishStaleLoad();
        return;
      }
      _fail(error, clearData: !loadMore);
    } catch (_) {
      if (generation != _generation) {
        await _finishStaleLoad();
        return;
      }
      _fail(_unexpectedError(), clearData: !loadMore);
    }
  }

  Future<void> _finishStaleLoad() async {
    _isLoading = false;
    _isLoadingMore = false;
    if (!_reloadPending) return;
    _reloadPending = false;
    await _load(refresh: true);
  }

  void _fail(ApiException error, {required bool clearData}) {
    _isLoading = false;
    _isLoadingMore = false;
    _isInitialized = true;
    _errorMessage = error.message;
    _isForbidden = error.isForbidden;
    if (clearData) {
      _fees.clear();
      _hasMore = false;
      _page = 1;
    }
    notifyListeners();
  }
}

class AdminUnpaidFeesProvider extends ChangeNotifier {
  final AdminFeesService _service;

  List<AdminMonthlyFee> _all = const [];
  List<AdminMonthlyFee> _periodItems = const [];
  bool _isLoading = false;
  bool _isInitialized = false;
  bool _isForbidden = false;
  String? _errorMessage;
  String _search = '';
  String? _classId;
  String? _month;
  int? _year;
  int _periodGeneration = 0;
  List<AdminOption> _classOptions = const [];

  AdminUnpaidFeesProvider({AdminFeesService? service})
    : _service = service ?? AdminFeesService();

  static const List<String> _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  bool get _hasPeriodFilter => _month != null || _year != null;
  List<AdminMonthlyFee> get _source => _hasPeriodFilter ? _periodItems : _all;

  String _studentKey(String? name) => adminFeeStudentKey(name);

  static bool _isBeforeAdmission(AdminMonthlyFee fee) {
    final value = fee.raw['before_admission'];
    if (value == true || value == 1) return true;
    final text = value?.toString().trim().toLowerCase() ?? '';
    return text == 'true' || text == '1';
  }

  bool _outsideEnrollment(
    AdminFeeEnrollmentDates enrollment, {
    required AdminOption student,
    required String month,
    required int year,
  }) {
    final monthIndex = _monthNames.indexWhere(
      (name) => name.toLowerCase() == month.trim().toLowerCase(),
    );
    if (monthIndex < 0) return false;
    final periodStart = DateTime(year, monthIndex + 1, 1);
    final periodEnd = DateTime(year, monthIndex + 2, 0);
    final code = student.raw['student_id']?.toString();
    final admission = enrollment.admissionFor(
      id: student.id,
      code: code,
      name: student.label,
    );
    if (admission != null && admission.isAfter(periodEnd)) return true;
    final leftOn = enrollment.leftFor(
      id: student.id,
      code: code,
      name: student.label,
    );
    if (leftOn != null && leftOn.isBefore(periodStart)) return true;
    final rawLeft = parseAdminFeeDate(
      (student.raw['left_on'] ?? student.raw['leftOn'])?.toString(),
    );
    if (rawLeft != null && rawLeft.isBefore(periodStart)) return true;
    final rawAdmission = parseAdminFeeDate(
      (student.raw['admission_date'] ?? student.raw['admitted_at'])?.toString(),
    );
    if (rawAdmission != null && rawAdmission.isAfter(periodEnd)) return true;
    return false;
  }

  String? _studentRoll(AdminOption student) {
    final raw = student.raw;
    for (final key in const ['roll_number', 'roll_no', 'roll', 'rollNumber']) {
      final value = raw[key]?.toString().trim() ?? '';
      if (value.isNotEmpty) return value;
    }
    return null;
  }

  String _classNameFor(String? id) {
    final value = (id ?? '').trim();
    for (final option in _classOptions) {
      if (option.id == value) return option.label.trim().toLowerCase();
    }
    return value.toLowerCase();
  }

  bool _matchesClass(AdminMonthlyFee fee) {
    final selected = (_classId ?? '').trim();
    if (selected.isEmpty) return true;
    final selectedName = _classNameFor(selected);
    final feeClassId = (fee.classId ?? '').trim().toLowerCase();
    final feeClassName = (fee.className ?? '').trim().toLowerCase();
    return feeClassId == selected.toLowerCase() ||
        feeClassId == selectedName ||
        feeClassName == selectedName ||
        feeClassName == selected.toLowerCase();
  }

  /// Unbilled dues have no month or year, so a period filter only excludes
  /// rows that carry an explicit month or year from a different period.
  bool _matchesPeriod(AdminMonthlyFee fee) {
    final month = (fee.month ?? '').trim().toLowerCase();
    if (_month != null &&
        month.isNotEmpty &&
        month != _month!.trim().toLowerCase()) {
      return false;
    }
    final year = fee.paymentYear;
    if (_year != null && year != null && year != _year) return false;
    return true;
  }

  List<AdminMonthlyFee> get items {
    final query = _search.trim().toLowerCase();
    return _source
        .where((fee) {
          if (!_matchesClass(fee)) return false;
          if (!_matchesPeriod(fee)) return false;
          if (query.isEmpty) return true;
          return [
            fee.studentName ?? '',
            fee.className ?? '',
            fee.month ?? '',
            fee.rollNo ?? '',
            fee.parentPhone ?? '',
          ].join(' ').toLowerCase().contains(query);
        })
        .toList(growable: false);
  }

  List<AdminOption> get classes {
    if (_classOptions.isNotEmpty) return _classOptions;
    final seen = <String>{};
    final result = <AdminOption>[];
    for (final fee in _all) {
      final id = (fee.classId ?? '').trim().isNotEmpty
          ? fee.classId!.trim()
          : (fee.className ?? '').trim();
      if (id.isEmpty || !seen.add(id)) continue;
      result.add(
        AdminOption(
          id: id,
          label: (fee.className ?? '').trim().isEmpty ? id : fee.className!,
        ),
      );
    }
    return result;
  }

  Future<void> loadClasses() async {
    try {
      final options = await _service.getMonthlyFeeCreateOptions();
      if (options.classes.isNotEmpty) {
        _classOptions = options.classes;
        notifyListeners();
      }
    } catch (_) {}
  }

  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  bool get isForbidden => _isForbidden;
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;
  String get search => _search;
  String? get classId => _classId;
  String? get month => _month;
  int? get year => _year;
  List<AdminMonthlyFee> get allItems => List.unmodifiable(_source);
  bool get isEmpty => _source.isEmpty;
  num get totalDue => items.fold<num>(0, (sum, fee) => sum + fee.payable);

  Future<void> initialize() {
    if (_isInitialized || _isLoading) return Future.value();
    return refresh();
  }

  Future<void> refresh() async {
    if (_isLoading) return;
    if (_hasPeriodFilter) {
      await _reloadPeriod();
      return;
    }
    _isLoading = true;
    _errorMessage = null;
    _isForbidden = false;
    notifyListeners();
    try {
      final page = await _service.getUnpaidFees();
      _all = page.items;
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
    } on ApiException catch (error) {
      _isLoading = false;
      _isInitialized = true;
      _errorMessage = error.message;
      _isForbidden = error.isForbidden;
      notifyListeners();
    } catch (_) {
      _isLoading = false;
      _isInitialized = true;
      _errorMessage = _unexpectedError().message;
      notifyListeners();
    }
  }

  void setSearch(String value) {
    final next = value.trim();
    if (next == _search) return;
    _search = next;
    notifyListeners();
  }

  void setClassFilter(String? value) {
    final next = (value == null || value.isEmpty) ? null : value;
    if (next == _classId) return;
    if (_hasPeriodFilter) {
      updateFilters(classId: next, month: _month, year: _year);
      return;
    }
    _classId = next;
    notifyListeners();
  }

  void setMonthFilter(String? value) {
    final next = (value == null || value.isEmpty) ? null : value;
    if (next == _month) return;
    updateFilters(classId: _classId, month: next, year: _year);
  }

  void setYearFilter(int? value) {
    if (value == _year) return;
    updateFilters(classId: _classId, month: _month, year: value);
  }

  Future<void> updateFilters({
    String? classId,
    String? month,
    int? year,
  }) async {
    final nextClass = (classId == null || classId.trim().isEmpty)
        ? null
        : classId.trim();
    final nextMonth = (month == null || month.trim().isEmpty)
        ? null
        : month.trim();
    if (nextClass == _classId && nextMonth == _month && year == _year) return;
    _classId = nextClass;
    _month = nextMonth;
    _year = year;
    if (!_hasPeriodFilter) {
      _periodGeneration++;
      _periodItems = const [];
      notifyListeners();
      return;
    }
    notifyListeners();
    await _reloadPeriod();
  }

  Future<List<AdminOption>> _periodClasses() async {
    if (_classOptions.isNotEmpty) return _classOptions;
    try {
      final options = await _service.getMonthlyFeeCreateOptions();
      if (options.classes.isNotEmpty) {
        _classOptions = options.classes;
        return _classOptions;
      }
    } catch (_) {}
    return classes;
  }

  bool _optionMatches(AdminOption option, String selected) {
    final selectedLower = selected.trim().toLowerCase();
    if (selectedLower.isEmpty) return true;
    final selectedName = _classNameFor(selected);
    final id = option.id.trim().toLowerCase();
    final name = option.label.trim().toLowerCase();
    return id == selectedLower ||
        id == selectedName ||
        name == selectedName ||
        name == selectedLower;
  }

  num _periodAmountFor(
    List<AdminMonthlyFeeAmount> amounts,
    String classId,
    String? className,
  ) {
    final normalizedName = (className ?? '').trim().toLowerCase();
    for (final item in amounts) {
      if (!item.isActive) continue;
      if ((item.classId ?? '').trim() == classId) return item.amount;
      if (normalizedName.isNotEmpty &&
          (item.className ?? '').trim().toLowerCase() == normalizedName) {
        return item.amount;
      }
    }
    return 0;
  }

  Future<void> _reloadPeriod() async {
    final generation = ++_periodGeneration;
    final now = DateTime.now();
    final month = _month ?? _monthNames[now.month - 1];
    final year = _year ?? now.year;
    _isLoading = true;
    _errorMessage = null;
    _isForbidden = false;
    notifyListeners();
    try {
      final options = await _periodClasses();
      final selected = (_classId ?? '').trim();
      var targets = options
          .where((option) => _optionMatches(option, selected))
          .toList(growable: false);
      if (targets.isEmpty && selected.isNotEmpty) {
        final name = _classNameFor(selected);
        targets = [
          AdminOption(id: selected, label: name.isEmpty ? selected : name),
        ];
      }
      List<AdminMonthlyFeeAmount> amounts = const [];
      try {
        amounts = await _service.getMonthlyFeeAmounts();
      } catch (_) {}
      var enrollment = const AdminFeeEnrollmentDates();
      try {
        enrollment = await _service.getFeeEnrollmentDates();
      } catch (_) {}
      final items = <AdminMonthlyFee>[];
      for (final option in targets) {
        final className = option.label.trim().isEmpty
            ? _classNameFor(option.id)
            : option.label.trim();
        final fees = await _service.getAllMonthlyFees(
          classId: option.id,
          month: month,
          year: year,
        );
        final students = await _service.getStudentsByClass(option.id);
        final classAmount = _periodAmountFor(amounts, option.id, className);
        final byStudent = <String, AdminMonthlyFee>{};
        for (final fee in fees) {
          final key = _studentKey(fee.studentName);
          if (key.isNotEmpty) byStudent[key] = fee;
        }
        final seen = <String>{};
        for (final student in students) {
          final key = _studentKey(student.label);
          if (key.isNotEmpty) seen.add(key);
          final fee = key.isEmpty ? null : byStudent[key];
          if (fee != null && _isBeforeAdmission(fee)) continue;
          if (_outsideEnrollment(
            enrollment,
            student: student,
            month: month,
            year: year,
          )) {
            continue;
          }
          if (fee != null) {
            if (fee.isPaid || fee.isCancelled) continue;
            items.add(
              AdminMonthlyFee(
                id: fee.id,
                studentId: student.id,
                studentName: student.label,
                classId: option.id,
                className: className.isEmpty ? fee.className : className,
                rollNo: _studentRoll(student) ?? fee.rollNo,
                parentPhone: student.subtitle ?? fee.parentPhone,
                month: fee.month ?? month,
                paymentYear: fee.paymentYear ?? year,
                amount: fee.amount > 0 ? fee.amount : classAmount,
                discount: fee.discount,
                status: 'unpaid',
                paidDate: fee.paidDate,
                notes: fee.notes,
                raw: fee.raw,
              ),
            );
            continue;
          }
          items.add(
            AdminMonthlyFee(
              id: 'student-${student.id}',
              studentId: student.id,
              studentName: student.label,
              classId: option.id,
              className: className.isEmpty ? null : className,
              rollNo: _studentRoll(student),
              parentPhone: student.subtitle,
              month: month,
              paymentYear: year,
              amount: classAmount,
              status: 'unbilled',
              raw: student.raw,
            ),
          );
        }
        for (final fee in fees) {
          final key = _studentKey(fee.studentName);
          if (key.isEmpty || seen.contains(key)) continue;
          if (fee.isPaid || fee.isCancelled) continue;
          if (_isBeforeAdmission(fee)) continue;
          if (_outsideEnrollment(
            enrollment,
            student: AdminOption(
              id: fee.studentId ?? '',
              label: fee.studentName ?? '',
            ),
            month: month,
            year: year,
          )) {
            continue;
          }
          items.add(
            AdminMonthlyFee(
              id: fee.id,
              studentId: fee.studentId,
              studentName: fee.studentName,
              classId: option.id,
              className: className.isEmpty ? fee.className : className,
              rollNo: fee.rollNo,
              parentPhone: fee.parentPhone,
              month: fee.month ?? month,
              paymentYear: fee.paymentYear ?? year,
              amount: fee.amount > 0 ? fee.amount : classAmount,
              discount: fee.discount,
              status: 'unpaid',
              paidDate: fee.paidDate,
              notes: fee.notes,
              raw: fee.raw,
            ),
          );
        }
      }
      if (generation != _periodGeneration) return;
      _periodItems = items;
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
    } on ApiException catch (error) {
      if (generation != _periodGeneration) return;
      _isLoading = false;
      _isInitialized = true;
      _errorMessage = error.message;
      _isForbidden = error.isForbidden;
      notifyListeners();
    } catch (_) {
      if (generation != _periodGeneration) return;
      _isLoading = false;
      _isInitialized = true;
      _errorMessage = _unexpectedError().message;
      notifyListeners();
    }
  }
}

class AdminFeeCollectProvider extends ChangeNotifier {
  final AdminFeesService _service;

  AdminFeeCollectionOptions? _options;
  List<AdminOption> _students = const [];
  bool _isLoading = false;
  bool _isSaving = false;
  bool _isLoadingStudents = false;
  bool _isInitialized = false;
  String? _errorMessage;
  String? _saveError;
  int _saveGeneration = 0;

  AdminFeeCollectProvider({AdminFeesService? service})
    : _service = service ?? AdminFeesService();

  AdminFeeCollectionOptions? get options => _options;
  List<AdminOption> get students => _students;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get isLoadingStudents => _isLoadingStudents;
  bool get isInitialized => _isInitialized;
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;
  String? get saveError => _saveError;

  Future<void> initialize() async {
    if (_isInitialized || _isLoading) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _options = await _service.getFeeCollectionCreateOptions();
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
    } on ApiException catch (error) {
      _isLoading = false;
      _isInitialized = true;
      _errorMessage = error.message;
      notifyListeners();
    } catch (_) {
      _isLoading = false;
      _isInitialized = true;
      _errorMessage = _unexpectedError().message;
      notifyListeners();
    }
  }

  Future<void> loadStudents(String classId) async {
    _isLoadingStudents = true;
    _students = const [];
    notifyListeners();
    try {
      final result = await _service.getFeeCollectionStudents(classId);
      _students = result;
    } catch (_) {
      _students = const [];
    }
    _isLoadingStudents = false;
    notifyListeners();
  }

  Future<AdminMutationResult?> saveCollection({
    required String classId,
    required String studentId,
    required String date,
    required List<AdminFeeLine> fees,
  }) async {
    if (_isSaving) return null;
    _isSaving = true;
    _saveError = null;
    final generation = ++_saveGeneration;
    notifyListeners();
    try {
      final result = await _service.createFeeCollection(
        classId: classId,
        studentId: studentId,
        date: date,
        fees: fees,
      );
      if (generation == _saveGeneration) {
        _isSaving = false;
        notifyListeners();
      }
      return result;
    } on ApiException catch (error) {
      if (generation == _saveGeneration) {
        _isSaving = false;
        _saveError = error.message;
        notifyListeners();
      }
      return null;
    } catch (_) {
      if (generation == _saveGeneration) {
        _isSaving = false;
        _saveError = _unexpectedError().message;
        notifyListeners();
      }
      return null;
    }
  }
}

class AdminMonthlyFeeFormProvider extends ChangeNotifier {
  final AdminFeesService _service;
  final String? _feeId;

  AdminMonthlyFeeOptions? _options;
  AdminMonthlyFee? _existing;
  bool _isLoading = false;
  bool _isLoadingForm = false;
  bool _isInitialized = false;
  bool _isSaving = false;
  String? _errorMessage;
  String? _saveError;
  Map<String, List<String>> _fieldErrors = const {};
  int _generation = 0;

  AdminMonthlyFeeFormProvider({AdminFeesService? service, String? feeId})
    : _service = service ?? AdminFeesService(),
      _feeId = feeId;

  AdminMonthlyFeeOptions? get options => _options;
  AdminMonthlyFee? get existing => _existing;
  bool get isEditing => _feeId != null && _feeId.isNotEmpty;
  bool get isLoading => _isLoading;
  bool get isLoadingForm => _isLoadingForm;
  bool get isInitialized => _isInitialized;
  bool get isSaving => _isSaving;
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;
  String? get saveError => _saveError;
  Map<String, List<String>> get fieldErrors => _fieldErrors;

  Future<void> retry() async {
    _isInitialized = false;
    _errorMessage = null;
    await initialize();
  }

  Future<void> initialize() async {
    if (_isInitialized || _isLoading) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _options = isEditing
          ? await _service.getMonthlyFeeEditOptions(_feeId!)
          : await _service.getMonthlyFeeCreateOptions();
      if (isEditing) {
        try {
          _existing = await _service.getMonthlyFee(_feeId!);
        } catch (_) {}
      }
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
    } on ApiException catch (error) {
      _isLoading = false;
      _isInitialized = true;
      _errorMessage = error.message;
      notifyListeners();
    } catch (_) {
      _isLoading = false;
      _isInitialized = true;
      _errorMessage = _unexpectedError().message;
      notifyListeners();
    }
  }

  Future<List<AdminOption>> loadStudentsByClass(String classId) async {
    _isLoadingForm = true;
    notifyListeners();
    try {
      return await _service.getStudentsByClass(classId);
    } catch (_) {
      return const [];
    } finally {
      _isLoadingForm = false;
      notifyListeners();
    }
  }

  Future<num?> lookupClassAmount(String classId) async {
    try {
      return await _service.getClassMonthlyFeeAmount(classId);
    } catch (_) {
      return null;
    }
  }

  Future<AdminMutationResult?> save({
    required String studentId,
    required int year,
    required String month,
    required num amount,
    required num discount,
    required String status,
    String? paidDate,
    String? notes,
    String? updateId,
  }) async {
    if (_isSaving) return null;
    _isSaving = true;
    _saveError = null;
    _fieldErrors = const {};
    final generation = ++_generation;
    notifyListeners();
    final fields = <String, dynamic>{
      'student_id': int.tryParse(studentId) ?? studentId,
      'payment_year': year,
      'month': month,
      'amount': amount,
      'discount': discount,
      'status': status,
      if (status == 'paid' && paidDate != null && paidDate.isNotEmpty)
        'paid_date': paidDate,
      if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
    };
    try {
      final targetId = updateId ?? (isEditing ? _feeId : null);
      final result = targetId != null && targetId.isNotEmpty
          ? await _service.updateMonthlyFee(targetId, fields: fields)
          : await _service.createMonthlyFee(fields: fields);
      if (generation == _generation) {
        _isSaving = false;
        notifyListeners();
      }
      return result;
    } on ApiException catch (error) {
      if (generation == _generation) {
        _isSaving = false;
        _saveError = error.message;
        _fieldErrors = error.fieldErrors;
        notifyListeners();
      }
      return null;
    } catch (_) {
      if (generation == _generation) {
        _isSaving = false;
        _saveError = _unexpectedError().message;
        notifyListeners();
      }
      return null;
    }
  }
}

class AdminOtherFeesProvider extends ChangeNotifier {
  final AdminFeesService _service;

  final List<AdminOtherFeeReceipt> _receipts = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isInitialized = false;
  bool _isForbidden = false;
  String? _errorMessage;
  String _search = '';
  String? _classId;
  String? _month;
  int? _year;
  String? _feeType;
  List<AdminOption> _classOptions = const [];
  List<AdminFeeType> _feeTypes = const [];
  int _page = 1;
  bool _hasMore = false;
  int _generation = 0;

  AdminOtherFeesProvider({AdminFeesService? service})
    : _service = service ?? AdminFeesService();

  static const List<String> _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  String? get classId => _classId;
  String? get month => _month;
  int? get year => _year;
  String? get feeType => _feeType;
  List<AdminFeeType> get feeTypes => _feeTypes;
  bool get hasFilters =>
      _classId != null || _month != null || _year != null || _feeType != null;

  List<AdminOption> get classes {
    if (_classOptions.isNotEmpty) return _classOptions;
    final seen = <String>{};
    return [
      for (final item in _receipts)
        if (((item.classId ?? '').trim().isNotEmpty ||
                (item.className ?? '').trim().isNotEmpty) &&
            seen.add(
              (item.classId ?? '').trim().isNotEmpty
                  ? item.classId!.trim()
                  : item.className!.trim(),
            ))
          AdminOption(
            id: (item.classId ?? '').trim().isNotEmpty
                ? item.classId!.trim()
                : item.className!.trim(),
            label: (item.className ?? '').trim().isEmpty
                ? (item.classId ?? '')
                : item.className!.trim(),
          ),
    ];
  }

  String _classNameFor(String id) {
    for (final option in classes) {
      if (option.id == id) return option.label.trim().toLowerCase();
    }
    return id.trim().toLowerCase();
  }

  bool _matchesClass(AdminOtherFeeReceipt item) {
    final selected = (_classId ?? '').trim();
    if (selected.isEmpty) return true;
    final selectedName = _classNameFor(selected);
    final classId = (item.classId ?? '').trim().toLowerCase();
    final className = (item.className ?? '').trim().toLowerCase();
    return classId == selected.toLowerCase() ||
        classId == selectedName ||
        className == selectedName ||
        className == selected.toLowerCase();
  }

  bool _matchesPeriod(AdminOtherFeeReceipt item) {
    if (_month == null && _year == null) return true;
    final parsed = parseAdminFeeDate(item.date);
    if (parsed == null) return false;
    if (_year != null && parsed.year != _year) return false;
    if (_month != null &&
        _monthNames[parsed.month - 1].toLowerCase() !=
            _month!.trim().toLowerCase()) {
      return false;
    }
    return true;
  }

  bool _matchesFeeType(AdminOtherFeeReceipt item) {
    final selected = (_feeType ?? '').trim();
    if (selected.isEmpty) return true;
    String? selectedName;
    for (final type in _feeTypes) {
      if (type.id == selected) selectedName = type.name.trim().toLowerCase();
    }
    return item.feeLines.any((line) {
      final id = (line.feeTypeId ?? '').trim();
      final name = (line.feeTypeName ?? '').trim().toLowerCase();
      return id == selected ||
          name == selected.toLowerCase() ||
          (selectedName != null && name == selectedName);
    });
  }

  List<AdminOtherFeeReceipt> get receipts =>
      AdminOtherFeeReceipt.groupByStudentAndDate(_receipts);
  List<AdminOtherFeeReceipt> get filteredReceipts {
    final query = _search.trim().toLowerCase();
    return receipts
        .where((item) {
          if (!_matchesClass(item) ||
              !_matchesPeriod(item) ||
              !_matchesFeeType(item)) {
            return false;
          }
          if (query.isEmpty) return true;
          return [
            item.studentName ?? '',
            item.className ?? '',
            item.date ?? '',
            item.notes ?? '',
            item.totalAmount.toString(),
            for (final line in item.feeLines) line.feeTypeName ?? '',
          ].join(' ').toLowerCase().contains(query);
        })
        .toList(growable: false);
  }

  void updateFilters({
    String? classId,
    String? month,
    int? year,
    String? feeType,
  }) {
    String? clean(String? value) =>
        (value == null || value.trim().isEmpty) ? null : value.trim();
    _classId = clean(classId);
    _month = clean(month);
    _year = year;
    _feeType = clean(feeType);
    notifyListeners();
  }

  Future<void> loadFilterOptions() async {
    try {
      final options = await _service.getMonthlyFeeCreateOptions();
      if (options.classes.isNotEmpty) _classOptions = options.classes;
    } catch (_) {}
    try {
      _feeTypes = await _service.getFeeTypes();
    } catch (_) {}
    notifyListeners();
  }

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isInitialized => _isInitialized;
  bool get isForbidden => _isForbidden;
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;
  String get search => _search;
  bool get hasMore => _hasMore;
  bool get isEmpty => _receipts.isEmpty;

  void setSearch(String value) {
    final next = value.trim();
    if (next == _search) return;
    _search = next;
    notifyListeners();
  }

  Future<void> initialize() {
    if (_isInitialized || _isLoading) return Future.value();
    return refresh();
  }

  Future<void> refresh() => _load(refresh: true);

  Future<void> retry() => _load(refresh: true);

  Future<void> loadMore() {
    if (_isLoading || _isLoadingMore || !_hasMore) return Future.value();
    return _load(loadMore: true);
  }

  Future<void> _load({bool refresh = false, bool loadMore = false}) async {
    if (_isLoading || _isLoadingMore) return;
    final targetPage = loadMore ? _page + 1 : 1;
    _isLoading = !loadMore;
    _isLoadingMore = loadMore;
    _errorMessage = null;
    if (refresh) _isForbidden = false;
    final generation = ++_generation;
    notifyListeners();
    try {
      final items = <AdminOtherFeeReceipt>[];
      final ids = <String>{};
      var pageNumber = targetPage;
      var hasMore = true;
      AdminFinancePage? page;
      while (hasMore && pageNumber <= 50) {
        page = await _service.getFinances(page: pageNumber);
        if (generation != _generation) return;
        for (final item in page.items) {
          if (ids.add(item.id)) items.add(item);
        }
        hasMore =
            !loadMore &&
            page.hasMore &&
            page.items.isNotEmpty &&
            page.page >= pageNumber;
        pageNumber++;
      }
      if (page == null) return;
      if (loadMore) {
        final existing = _receipts.map((item) => item.id).toSet();
        _receipts.addAll(items.where((item) => existing.add(item.id)));
        _hasMore = page.hasMore;
      } else {
        _receipts
          ..clear()
          ..addAll(items);
        _hasMore = false;
      }
      _page = page.page;
      _isLoading = false;
      _isLoadingMore = false;
      _isInitialized = true;
      _isForbidden = false;
      notifyListeners();
    } on ApiException catch (error) {
      if (generation != _generation) return;
      _fail(error, clearData: !loadMore);
    } catch (_) {
      if (generation != _generation) return;
      _fail(_unexpectedError(), clearData: !loadMore);
    }
  }

  void _fail(ApiException error, {required bool clearData}) {
    _isLoading = false;
    _isLoadingMore = false;
    _isInitialized = true;
    _errorMessage = error.message;
    _isForbidden = error.isForbidden;
    if (clearData) {
      _receipts.clear();
      _hasMore = false;
      _page = 1;
    }
    notifyListeners();
  }
}

class AdminOtherFeeFormProvider extends ChangeNotifier {
  final AdminFeesService _service;
  final String? _financeId;

  AdminFeeCollectionOptions? _options;
  List<AdminOption> _students = const [];
  AdminOtherFeeReceipt? _existing;
  bool _isLoading = false;
  bool _isLoadingStudents = false;
  bool _isInitialized = false;
  bool _isSaving = false;
  String? _errorMessage;
  String? _saveError;
  Map<String, List<String>> _fieldErrors = const {};

  AdminOtherFeeFormProvider({AdminFeesService? service, String? financeId})
    : _service = service ?? AdminFeesService(),
      _financeId = financeId;

  AdminFeeCollectionOptions? get options => _options;
  List<AdminOption> get students => _students;
  AdminOtherFeeReceipt? get existing => _existing;
  bool get isEditing => _financeId != null && _financeId.isNotEmpty;
  bool get isLoading => _isLoading;
  bool get isLoadingStudents => _isLoadingStudents;
  bool get isInitialized => _isInitialized;
  bool get isSaving => _isSaving;
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;
  String? get saveError => _saveError;
  Map<String, List<String>> get fieldErrors => _fieldErrors;

  Future<void> retry() async {
    _isInitialized = false;
    _errorMessage = null;
    await initialize();
  }

  Future<void> initialize() async {
    if (_isInitialized || _isLoading) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _options = isEditing
          ? await _service.getFinanceEditOptions(_financeId!)
          : await _service.getFeeCollectionCreateOptions();
      if (_options!.feeTypes.isEmpty) {
        try {
          final types = await _service.getFeeTypes();
          _options = AdminFeeCollectionOptions(
            classes: _options!.classes,
            feeTypes: [
              for (final type in types)
                if (type.isActive) AdminOption(id: type.id, label: type.name),
            ],
            students: _options!.students,
            currentValues: _options!.currentValues,
            currentFees: _options!.currentFees,
            raw: _options!.raw,
          );
        } catch (_) {}
      }
      if (isEditing) {
        try {
          _existing = await _service.getFinance(_financeId!);
        } catch (_) {}
      }
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
    } on ApiException catch (error) {
      _isLoading = false;
      _isInitialized = true;
      _errorMessage = error.message;
      notifyListeners();
    } catch (_) {
      _isLoading = false;
      _isInitialized = true;
      _errorMessage = _unexpectedError().message;
      notifyListeners();
    }
  }

  Future<void> loadStudents(String classId) async {
    _isLoadingStudents = true;
    _students = const [];
    notifyListeners();
    try {
      _students = await _service.getFeeCollectionStudents(classId);
    } catch (_) {
      _students = const [];
    }
    _isLoadingStudents = false;
    notifyListeners();
  }

  Future<AdminMutationResult?> save({
    required String classId,
    required String studentId,
    required String date,
    required List<AdminFeeLine> fees,
  }) async {
    if (_isSaving) return null;
    _isSaving = true;
    _saveError = null;
    notifyListeners();
    try {
      final result = isEditing
          ? await _service.updateFinance(
              _financeId!,
              studentId: studentId,
              date: date,
              fees: fees,
            )
          : await _service.createFeeCollection(
              classId: classId,
              studentId: studentId,
              date: date,
              fees: fees,
            );
      _isSaving = false;
      notifyListeners();
      return result;
    } on ApiException catch (error) {
      _isSaving = false;
      _saveError = error.message;
      _fieldErrors = error.fieldErrors;
      notifyListeners();
      return null;
    } catch (_) {
      _isSaving = false;
      _saveError = _unexpectedError().message;
      notifyListeners();
      return null;
    }
  }
}

class AdminFeeTypesProvider extends ChangeNotifier {
  final AdminFeesService _service;

  final List<AdminFeeType> _feeTypes = [];
  bool _isLoading = false;
  bool _isInitialized = false;
  bool _isForbidden = false;
  String? _errorMessage;
  String? _status;
  String _search = '';
  int _generation = 0;

  AdminFeeTypesProvider({AdminFeesService? service})
    : _service = service ?? AdminFeesService();

  String? get status => _status;
  String get search => _search;
  bool get hasFilters => _status != null;

  void updateFilters({String? status}) {
    _status = (status == null || status.trim().isEmpty) ? null : status.trim();
    notifyListeners();
  }

  void setSearch(String value) {
    final next = value.trim();
    if (next == _search) return;
    _search = next;
    notifyListeners();
  }

  List<AdminFeeType> get feeTypes {
    final query = _search.toLowerCase();
    return _feeTypes
        .where((type) {
          if (_status == 'active' && !type.isActive) return false;
          if (_status == 'inactive' && type.isActive) return false;
          if (query.isEmpty) return true;
          return '${type.name} ${type.description ?? ''}'
              .toLowerCase()
              .contains(query);
        })
        .toList(growable: false);
  }

  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  bool get isForbidden => _isForbidden;
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;
  bool get isEmpty => _feeTypes.isEmpty;

  Future<void> initialize() {
    if (_isInitialized || _isLoading) return Future.value();
    return refresh();
  }

  Future<void> refresh() async {
    if (_isLoading) return;
    _isLoading = true;
    _errorMessage = null;
    _isForbidden = false;
    final generation = ++_generation;
    notifyListeners();
    try {
      final items = await _service.getFeeTypes();
      if (generation != _generation) return;
      _feeTypes
        ..clear()
        ..addAll(items);
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
    } on ApiException catch (error) {
      if (generation != _generation) return;
      _isLoading = false;
      _isInitialized = true;
      _errorMessage = error.message;
      _isForbidden = error.isForbidden;
      notifyListeners();
    } catch (_) {
      if (generation != _generation) return;
      _isLoading = false;
      _isInitialized = true;
      _errorMessage = _unexpectedError().message;
      notifyListeners();
    }
  }
}

class AdminFeeTypeFormProvider extends ChangeNotifier {
  final AdminFeesService _service;
  final String? _feeTypeId;

  AdminFeeTypeFormOptions? _options;
  bool _isLoading = false;
  bool _isInitialized = false;
  bool _isSaving = false;
  String? _errorMessage;
  String? _saveError;
  Map<String, List<String>> _fieldErrors = const {};

  AdminFeeTypeFormProvider({AdminFeesService? service, String? feeTypeId})
    : _service = service ?? AdminFeesService(),
      _feeTypeId = feeTypeId;

  AdminFeeTypeFormOptions? get options => _options;
  bool get isEditing => _feeTypeId != null && _feeTypeId.isNotEmpty;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  bool get isSaving => _isSaving;
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;
  String? get saveError => _saveError;
  Map<String, List<String>> get fieldErrors => _fieldErrors;

  Future<void> retry() async {
    _isInitialized = false;
    _errorMessage = null;
    await initialize();
  }

  Future<void> initialize() async {
    if (_isInitialized || _isLoading) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _options = isEditing
          ? await _service.getFeeTypeEditOptions(_feeTypeId!)
          : await _service.getFeeTypeCreateOptions();
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
    } on ApiException catch (error) {
      _isLoading = false;
      _isInitialized = true;
      _errorMessage = error.message;
      notifyListeners();
    } catch (_) {
      _isLoading = false;
      _isInitialized = true;
      _errorMessage = _unexpectedError().message;
      notifyListeners();
    }
  }

  Future<AdminMutationResult?> save({
    required String name,
    String? description,
    required bool isActive,
  }) async {
    if (_isSaving) return null;
    _isSaving = true;
    _saveError = null;
    notifyListeners();
    try {
      final result = isEditing
          ? await _service.updateFeeType(
              _feeTypeId!,
              name: name,
              description: description,
              isActive: isActive,
            )
          : await _service.createFeeType(
              name: name,
              description: description,
              isActive: isActive,
            );
      _isSaving = false;
      notifyListeners();
      return result;
    } on ApiException catch (error) {
      _isSaving = false;
      _saveError = error.message;
      _fieldErrors = error.fieldErrors;
      notifyListeners();
      return null;
    } catch (_) {
      _isSaving = false;
      _saveError = _unexpectedError().message;
      notifyListeners();
      return null;
    }
  }
}

class AdminClassFeesProvider extends ChangeNotifier {
  final AdminFeesService _service;

  final List<AdminMonthlyFeeAmount> _amounts = [];
  List<AdminOption> _classes = const [];
  bool _isLoading = false;
  bool _isInitialized = false;
  bool _isForbidden = false;
  String? _errorMessage;
  String? _classId;
  String? _status;
  String _search = '';
  int _generation = 0;

  AdminClassFeesProvider({AdminFeesService? service})
    : _service = service ?? AdminFeesService();

  String? get classId => _classId;
  String? get status => _status;
  String get search => _search;
  bool get hasFilters => _classId != null || _status != null;

  List<AdminOption> get classes {
    if (_classes.isNotEmpty) return _classes;
    final seen = <String>{};
    return [
      for (final item in _amounts)
        if ((item.className ?? item.classId ?? '').trim().isNotEmpty &&
            seen.add((item.className ?? item.classId)!.trim()))
          AdminOption(
            id: (item.className ?? item.classId)!.trim(),
            label: (item.className ?? item.classId)!.trim(),
          ),
    ];
  }

  void updateFilters({String? classId, String? status}) {
    String? clean(String? value) =>
        (value == null || value.trim().isEmpty) ? null : value.trim();
    _classId = clean(classId);
    _status = clean(status);
    notifyListeners();
  }

  void setSearch(String value) {
    final next = value.trim();
    if (next == _search) return;
    _search = next;
    notifyListeners();
  }

  String _classNameFor(String id) {
    for (final option in classes) {
      if (option.id == id) return option.label.trim().toLowerCase();
    }
    return id.trim().toLowerCase();
  }

  List<AdminMonthlyFeeAmount> get amounts {
    final query = _search.toLowerCase();
    return _amounts
        .where((item) {
          if (_status == 'active' && !item.isActive) return false;
          if (_status == 'inactive' && item.isActive) return false;
          final selected = (_classId ?? '').trim();
          if (selected.isNotEmpty) {
            final name = _classNameFor(selected);
            final itemId = (item.classId ?? '').trim().toLowerCase();
            final itemName = (item.className ?? '').trim().toLowerCase();
            if (itemId != selected.toLowerCase() &&
                itemId != name &&
                itemName != name &&
                itemName != selected.toLowerCase()) {
              return false;
            }
          }
          if (query.isEmpty) return true;
          return '${item.className ?? ''} ${item.amount}'
              .toLowerCase()
              .contains(query);
        })
        .toList(growable: false);
  }

  Future<void> loadClasses() async {
    try {
      final classes = await _service.getMonthlyFeeAmountClasses();
      if (classes.isNotEmpty) {
        _classes = classes;
        notifyListeners();
        return;
      }
    } catch (_) {}
    try {
      final options = await _service.getMonthlyFeeCreateOptions();
      if (options.classes.isNotEmpty) {
        _classes = options.classes;
        notifyListeners();
      }
    } catch (_) {}
  }

  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  bool get isForbidden => _isForbidden;
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;
  bool get isEmpty => _amounts.isEmpty;

  Future<void> initialize() {
    if (_isInitialized || _isLoading) return Future.value();
    return refresh();
  }

  Future<void> refresh() async {
    if (_isLoading) return;
    _isLoading = true;
    _errorMessage = null;
    _isForbidden = false;
    final generation = ++_generation;
    notifyListeners();
    try {
      final items = await _service.getMonthlyFeeAmounts();
      if (generation != _generation) return;
      _amounts
        ..clear()
        ..addAll(items);
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
    } on ApiException catch (error) {
      if (generation != _generation) return;
      _isLoading = false;
      _isInitialized = true;
      _errorMessage = error.message;
      _isForbidden = error.isForbidden;
      notifyListeners();
    } catch (_) {
      if (generation != _generation) return;
      _isLoading = false;
      _isInitialized = true;
      _errorMessage = _unexpectedError().message;
      notifyListeners();
    }
  }
}

class AdminClassFeeFormProvider extends ChangeNotifier {
  final AdminFeesService _service;
  final String? _amountId;

  AdminMonthlyFeeAmountOptions? _options;
  bool _isLoading = false;
  bool _isInitialized = false;
  bool _isSaving = false;
  String? _errorMessage;
  String? _saveError;
  Map<String, List<String>> _fieldErrors = const {};

  AdminClassFeeFormProvider({AdminFeesService? service, String? amountId})
    : _service = service ?? AdminFeesService(),
      _amountId = amountId;

  AdminMonthlyFeeAmountOptions? get options => _options;
  bool get isEditing => _amountId != null && _amountId.isNotEmpty;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  bool get isSaving => _isSaving;
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;
  String? get saveError => _saveError;
  Map<String, List<String>> get fieldErrors => _fieldErrors;

  Future<void> retry() async {
    _isInitialized = false;
    _errorMessage = null;
    await initialize();
  }

  Future<void> initialize() async {
    if (_isInitialized || _isLoading) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _options = isEditing
          ? await _service.getMonthlyFeeAmountEditOptions(_amountId!)
          : await _service.getMonthlyFeeAmountCreateOptions();
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
    } on ApiException catch (error) {
      _isLoading = false;
      _isInitialized = true;
      _errorMessage = error.message;
      notifyListeners();
    } catch (_) {
      _isLoading = false;
      _isInitialized = true;
      _errorMessage = _unexpectedError().message;
      notifyListeners();
    }
  }

  Future<AdminMutationResult?> save({
    required String classId,
    required num amount,
    required String status,
  }) async {
    if (_isSaving) return null;
    _isSaving = true;
    _saveError = null;
    notifyListeners();
    try {
      final result = isEditing
          ? await _service.updateMonthlyFeeAmount(
              _amountId!,
              classId: classId,
              amount: amount,
              status: status,
            )
          : await _service.createMonthlyFeeAmount(
              classId: classId,
              amount: amount,
              status: status,
            );
      _isSaving = false;
      notifyListeners();
      return result;
    } on ApiException catch (error) {
      _isSaving = false;
      _saveError = error.message;
      _fieldErrors = error.fieldErrors;
      notifyListeners();
      return null;
    } catch (_) {
      _isSaving = false;
      _saveError = _unexpectedError().message;
      notifyListeners();
      return null;
    }
  }
}

class AdminFeeReportsProvider extends ChangeNotifier {
  final AdminFeesService _service;

  AdminFeeReport? _report;
  bool _isLoading = false;
  String? _errorMessage;
  String? _mode;
  String? _targetId;
  int? _year;
  List<AdminOption> _classes = const [];
  int _generation = 0;

  AdminFeeReportsProvider({AdminFeesService? service})
    : _service = service ?? AdminFeesService();

  AdminFeeReport? get report => _report;
  bool get isLoading => _isLoading;
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;
  String? get mode => _mode;
  String? get targetId => _targetId;
  int? get year => _year;
  List<AdminOption> get classes => _classes;

  Future<void> loadFilterOptions() async {
    try {
      final options = await _service.getMonthlyFeeCreateOptions();
      if (options.classes.isNotEmpty) {
        _classes = options.classes;
        notifyListeners();
        return;
      }
    } catch (_) {}
    try {
      final amounts = await _service.getMonthlyFeeAmounts();
      final seen = <String>{};
      final classes = <AdminOption>[];
      for (final item in amounts) {
        final id = item.classId?.trim() ?? '';
        if (id.isEmpty || !seen.add(id)) continue;
        classes.add(
          AdminOption(
            id: id,
            label: (item.className ?? '').trim().isEmpty
                ? id
                : item.className!.trim(),
          ),
        );
      }
      if (classes.isNotEmpty) {
        _classes = classes;
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> loadClassReport({required String classId, int? year}) async {
    _mode = 'class';
    _targetId = classId;
    _year = year;
    await _load(() => _service.getClassFeeReport(classId: classId, year: year));
  }

  Future<void> loadStudentReport({required String studentId, int? year}) async {
    _mode = 'student';
    _targetId = studentId;
    _year = year;
    await _load(
      () => _service.getStudentFeeReport(studentId: studentId, year: year),
    );
  }

  Future<void> _load(Future<AdminFeeReport> Function() request) async {
    if (_isLoading) return;
    _isLoading = true;
    _errorMessage = null;
    final generation = ++_generation;
    notifyListeners();
    try {
      final report = await request();
      if (generation != _generation) return;
      _report = report;
      _isLoading = false;
      notifyListeners();
    } on ApiException catch (error) {
      if (generation != _generation) return;
      _isLoading = false;
      _errorMessage = error.message;
      notifyListeners();
    } catch (_) {
      if (generation != _generation) return;
      _isLoading = false;
      _errorMessage = _unexpectedError().message;
      notifyListeners();
    }
  }
}

class AdminFeeReminderProvider extends ChangeNotifier {
  final AdminFeesService _service;

  bool _isSending = false;
  String? _errorMessage;
  Map<String, List<String>> _fieldErrors = const {};

  Map<String, List<String>> get fieldErrors => _fieldErrors;

  AdminFeeReminderProvider({AdminFeesService? service})
    : _service = service ?? AdminFeesService();

  bool get isSending => _isSending;
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;

  Future<AdminMutationResult?> send({
    required String title,
    required String message,
    required String audience,
    required String deliveryChannel,
    String? classId,
    List<String>? userIds,
  }) async {
    if (_isSending) return null;
    _isSending = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final result = await _service.sendFeeReminder(
        title: title,
        message: message,
        audience: audience,
        deliveryChannel: deliveryChannel,
        classId: classId,
        userIds: userIds,
      );
      _isSending = false;
      notifyListeners();
      return result;
    } on ApiException catch (error) {
      _isSending = false;
      _errorMessage = error.message;
      _fieldErrors = error.fieldErrors;
      notifyListeners();
      return null;
    } catch (_) {
      _isSending = false;
      _errorMessage = _unexpectedError().message;
      notifyListeners();
      return null;
    }
  }
}
