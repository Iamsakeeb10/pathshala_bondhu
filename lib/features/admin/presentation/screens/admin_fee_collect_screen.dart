import '../../../../shared/widgets/loading_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_filter_chip.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../data/services/admin_fees_service.dart';
import '../../models/admin_fees.dart';
import '../../models/admin_form_models.dart';
import '../../models/admin_session.dart';
import '../../providers/admin_fees_providers.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_module_access.dart';
import '../widgets/admin_fee_widgets.dart';
import '../widgets/admin_form_widgets.dart';
import 'admin_monthly_fee_receipt_screen.dart';
import '../widgets/admin_list_ui.dart';

class AdminFeeCollectScreen extends StatefulWidget {
  final AdminSession session;
  final String? feeId;
  final AdminMonthlyFee? initialFee;
  final String? initialMonth;
  final int? initialYear;
  final String? initialStudentId;
  final String? initialClassId;
  final AdminFeesService? service;
  final bool collectFromDues;
  final List<AdminMonthlyFee> dueRecords;

  const AdminFeeCollectScreen({
    super.key,
    required this.session,
    this.feeId,
    this.initialFee,
    this.initialMonth,
    this.initialYear,
    this.initialStudentId,
    this.initialClassId,
    this.service,
    this.collectFromDues = false,
    this.dueRecords = const [],
  });

  @override
  State<AdminFeeCollectScreen> createState() => _AdminFeeCollectScreenState();
}

class _AdminFeeCollectScreenState extends State<AdminFeeCollectScreen> {
  late final AdminFeesService _service;
  late final AdminMonthlyFeeFormProvider _provider;
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _discountController = TextEditingController();
  final _notesController = TextEditingController();
  final _scrollController = ScrollController();
  final _monthSectionKey = GlobalKey();

  String? _classId;
  String? _studentId;
  int _year = DateTime.now().year;
  final Set<String> _months = {};
  String _status = 'paid';
  String? _paidDate;
  List<AdminOption> _students = const [];
  bool _prefilled = false;
  bool _savingBatch = false;
  final Set<String> _paidMonths = {};
  final Set<String> _cancelledMonths = {};
  final Set<String> _dueMonths = {};
  final Map<String, String> _pendingIds = {};
  final List<String> _savedReceiptIds = [];
  String? _partialMessage;
  int _historyGeneration = 0;
  bool _historyLoading = false;
  AdminFeeEnrollmentDates _historyEnrollment = const AdminFeeEnrollmentDates();
  String? _historyStudentCode;
  String? _historyStudentName;
  Map<String, List<String>> _fieldErrors = const {};
  bool _showMoreDetails = false;
  String? _monthSelectionError;

  String? _serverError(String field) {
    final errors = _fieldErrors[field];
    if (errors == null || errors.isEmpty) return null;
    return errors.first;
  }

  AdminAccessPolicy get _policy => AdminAccessPolicy(widget.session);
  bool get _isEditing =>
      !widget.collectFromDues &&
      widget.feeId != null &&
      widget.feeId!.isNotEmpty;

  bool _isUnavailable(String month) {
    if (_isEditing) return false;
    return _paidMonths.contains(month) || _cancelledMonths.contains(month);
  }

  List<String> get _selectedMonths => kAdminFeeMonths
      .where((month) => _months.contains(month) && !_isUnavailable(month))
      .toList();

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AdminFeesService();
    _provider = AdminMonthlyFeeFormProvider(
      service: _service,
      feeId: widget.feeId,
    );
    _amountController.addListener(_refreshSummary);
    _discountController.addListener(_refreshSummary);
    WidgetsBinding.instance.addPostFrameCallback((_) => _initialize());
  }

  void _refreshSummary() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _provider.dispose();
    _amountController
      ..removeListener(_refreshSummary)
      ..dispose();
    _discountController
      ..removeListener(_refreshSummary)
      ..dispose();
    _notesController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    if (!mounted) return;
    await _provider.initialize();
    if (!mounted) return;
    await _applyPrefill();
  }

  Future<void> _applyPrefill() async {
    if (_prefilled) return;
    _prefilled = true;
    final options = _provider.options;
    final existing = _provider.existing ?? widget.initialFee;
    final current = options?.currentValues ?? const <String, dynamic>{};

    final classId =
        widget.initialClassId ??
        existing?.classId ??
        _stringValue(current['class_id']);
    final studentId =
        widget.initialStudentId ??
        existing?.studentId ??
        _stringValue(current['student_id']);
    final amount = existing?.amount ?? _numberValue(current['amount']);
    final month =
        existing?.month ??
        widget.initialMonth ??
        _stringValue(current['month']);
    final year =
        existing?.paymentYear ??
        widget.initialYear ??
        _intValue(current['payment_year']) ??
        _intValue(current['year']) ??
        DateTime.now().year;
    final discount =
        existing?.discount ?? _numberValue(current['discount']) ?? 0;
    final status =
        existing?.status ?? _stringValue(current['status']) ?? 'paid';
    final paidDate = existing?.paidDate ?? _stringValue(current['paid_date']);
    final notes = existing?.notes ?? _stringValue(current['notes']);

    final normalizedStatus =
        const ['unpaid', 'unbilled', 'due'].contains(status)
        ? 'pending'
        : status;
    final resolvedStatus =
        const ['pending', 'paid', 'cancelled'].contains(normalizedStatus)
        ? normalizedStatus
        : 'paid';
    setState(() {
      _classId = classId;
      _studentId = studentId;
      _year = year;
      final canonical = _canonicalMonth(month);
      if (canonical != null) _months.add(canonical);
      _status = resolvedStatus;
      _paidDate =
          paidDate ??
          (resolvedStatus == 'paid' ? adminIsoDate(DateTime.now()) : null);
      _amountController.text = amount == null ? '' : _formatNumber(amount);
      _discountController.text = discount == 0 ? '' : _formatNumber(discount);
      _notesController.text = notes ?? '';
      if (discount != 0 || (notes ?? '').trim().isNotEmpty) {
        _showMoreDetails = true;
      }
      _students = options?.students ?? const [];
    });

    if (widget.collectFromDues) {
      final records = widget.dueRecords.isEmpty && widget.initialFee != null
          ? [widget.initialFee!]
          : widget.dueRecords;
      setState(() {
        for (final fee in records) {
          final month = _canonicalMonth(fee.month);
          if (month == null) continue;
          if ((fee.paymentYear ?? _year) != _year) continue;
          if (fee.isPaid) {
            _paidMonths.add(month);
            _months.remove(month);
          } else if (fee.isCancelled) {
            _cancelledMonths.add(month);
            _months.remove(month);
          } else if (fee.id.isNotEmpty) {
            _pendingIds[month] = fee.id;
            _dueMonths.add(month);
            _months.add(month);
          } else {
            _months.add(month);
          }
        }
      });
    }
    if (classId != null && classId.isNotEmpty) {
      if (amount == null) {
        final classAmount = await _provider.lookupClassAmount(classId);
        if (mounted && classAmount != null) {
          setState(() => _amountController.text = _formatNumber(classAmount));
        }
      }
      final students = await _provider.loadStudentsByClass(classId);
      if (mounted) {
        setState(() {
          if (students.isNotEmpty) {
            _students = students;
          } else if (_students.isEmpty) {
            _students = options?.students ?? const [];
          }
        });
      }
    }
    await _loadStudentHistory();
  }

  String? _canonicalMonth(String? value) {
    final text = value?.trim().toLowerCase() ?? '';
    if (text.isEmpty) return null;
    for (final month in kAdminFeeMonths) {
      final name = month.toLowerCase();
      if (text == name || RegExp('(^|[^a-z])$name([^a-z]|\$)').hasMatch(text)) {
        return month;
      }
    }
    final number = int.tryParse(text);
    if (number != null && number >= 1 && number <= 12) {
      return kAdminFeeMonths[number - 1];
    }
    return null;
  }

  int? _yearIn(String? value) {
    final match = RegExp(r'\b(20\d{2})\b').firstMatch(value ?? '');
    return match == null ? null : int.tryParse(match.group(1)!);
  }

  String _statusOf(Map<String, dynamic> raw, String? status) {
    final text = (status ?? '').trim().toLowerCase();
    if (text.isNotEmpty) return text;
    for (final key in const ['is_paid', 'paid']) {
      final value = raw[key];
      if (value == true || value == 1 || value == '1' || value == 'true') {
        return 'paid';
      }
    }
    return '';
  }

  bool _isBeforeAdmission(Map<String, dynamic> raw) {
    final value = raw['before_admission'];
    if (value == true || value == 1) return true;
    final text = value?.toString().trim().toLowerCase() ?? '';
    return text == 'true' || text == '1';
  }

  void _clearHistory() {
    _historyGeneration++;
    _historyLoading = false;
    _historyEnrollment = const AdminFeeEnrollmentDates();
    _historyStudentCode = null;
    _historyStudentName = null;
    _paidMonths.clear();
    _cancelledMonths.clear();
    _dueMonths.clear();
    _pendingIds.clear();
  }

  /// Months before the selected student joined are hidden from the month grid.
  bool _isBeforeJoining(String month) {
    if (_isEditing) return false;
    final studentId = _studentId?.trim() ?? '';
    if (studentId.isEmpty) return false;
    final index = kAdminFeeMonths.indexOf(month);
    if (index < 0) return false;
    final joinedOn = _historyEnrollment.admissionFor(
      id: studentId,
      code: _historyStudentCode,
      name: _historyStudentName,
    );
    if (joinedOn == null) return false;
    return joinedOn.isAfter(DateTime(_year, index + 2, 0));
  }

  List<String> get _visibleMonths => [
    for (final month in kAdminFeeMonths)
      if (!_isBeforeJoining(month)) month,
  ];

  Future<void> _loadStudentHistory() async {
    final studentId = _studentId?.trim() ?? '';
    if (studentId.isEmpty || _isEditing) {
      if (_historyLoading && mounted) {
        setState(() => _historyLoading = false);
      }
      return;
    }
    if (!canManageFees(_policy, AdminAction.view)) {
      if (_historyLoading && mounted) {
        setState(() => _historyLoading = false);
      }
      return;
    }
    final generation = ++_historyGeneration;
    setState(() => _historyLoading = true);
    final year = _year;
    final classId = _classId;
    final paid = <String>{};
    final cancelled = <String>{};
    final due = <String>{};
    final pending = <String, String>{};
    var loaded = false;

    final selectedStudent = _students
        .where((option) => option.id == studentId)
        .firstOrNull;
    final selectedName = selectedStudent?.label.trim();
    final studentRaw = selectedStudent?.raw ?? const <String, dynamic>{};
    final selectedCode =
        (studentRaw['student_code'] ??
                studentRaw['studentCode'] ??
                studentRaw['student_id'])
            ?.toString()
            .trim();
    final joinedOn = parseAdminFeeDate(
      (studentRaw['joined_on'] ?? studentRaw['joinedOn'])?.toString(),
    );
    final optionLeftOn = parseAdminFeeDate(
      (studentRaw['left_on'] ?? studentRaw['leftOn'])?.toString(),
    );
    final enrollmentFuture = joinedOn != null
        ? Future.value(
            AdminFeeEnrollmentDates(
              admissionByKey: {
                'id:$studentId': joinedOn,
                if ((selectedCode ?? '').isNotEmpty)
                  'code:$selectedCode': joinedOn,
                if ((selectedName ?? '').isNotEmpty)
                  'name:${adminFeeStudentKey(selectedName)}': joinedOn,
              },
              leftByKey: {
                if (optionLeftOn != null) 'id:$studentId': optionLeftOn,
              },
            ),
          )
        : Future<AdminFeeEnrollmentDates>.sync(
            () => _service.getStudentEnrollmentDates(
              studentId: studentId,
              code: selectedCode,
              name: selectedName,
            ),
          ).catchError((_) => const AdminFeeEnrollmentDates());
    final reportFuture = Future<AdminFeeReport>.sync(
      () => _service.getStudentFeeReport(studentId: studentId, year: year),
    ).then<AdminFeeReport?>((report) => report).catchError((_) => null);
    final feesFuture = Future<List<AdminMonthlyFee>>.sync(
      () => _loadHistoryFees(classId: classId, year: year),
    ).then<List<AdminMonthlyFee>?>((fees) => fees).catchError((_) => null);

    var enrollment = const AdminFeeEnrollmentDates();
    try {
      enrollment = await enrollmentFuture;
    } catch (_) {}

    void classify({
      required String? monthValue,
      required String status,
      required String id,
      int? recordYear,
      bool hasRecord = true,
      bool beforeAdmission = false,
    }) {
      final month = _canonicalMonth(monthValue);
      if (month == null) return;
      if (recordYear != null && recordYear != year) return;
      final normalized = status.trim().toLowerCase();
      final isPaidStatus = normalized == 'paid' || normalized == 'completed';
      if (!isPaidStatus) {
        if (beforeAdmission) return;
        final monthIndex = kAdminFeeMonths.indexWhere(
          (name) => name.toLowerCase() == month.toLowerCase(),
        );
        if (monthIndex >= 0 &&
            enrollment.isOutsideMonth(
              id: studentId,
              code: selectedCode,
              name: selectedName,
              year: recordYear ?? year,
              monthIndex: monthIndex,
            )) {
          return;
        }
      }
      if (isPaidStatus) {
        paid.add(month);
        cancelled.remove(month);
        due.remove(month);
        pending.remove(month);
        return;
      }
      if (paid.contains(month)) return;
      if (normalized == 'cancelled' || normalized == 'canceled') {
        cancelled.add(month);
        due.remove(month);
        pending.remove(month);
        return;
      }
      if (normalized == 'pending' ||
          normalized == 'unpaid' ||
          normalized == 'unbilled' ||
          normalized == 'due' ||
          normalized == 'partial' ||
          normalized == 'partially_paid') {
        if (cancelled.contains(month)) return;
        due.add(month);
        if (hasRecord &&
            id.isNotEmpty &&
            (normalized == 'pending' ||
                normalized == 'partial' ||
                normalized == 'partially_paid')) {
          pending[month] = id;
        }
      }
    }

    try {
      final report = await reportFuture;
      if (report == null) throw StateError('Student report unavailable');
      loaded = true;
      for (final row in report.rows) {
        final rowStudent =
            row.raw['student_id']?.toString() ??
            (row.raw['student'] is Map
                ? (row.raw['student'] as Map)['id']?.toString()
                : null);
        if (rowStudent != null &&
            rowStudent.isNotEmpty &&
            rowStudent != studentId) {
          continue;
        }
        final id =
            row.raw['id']?.toString() ??
            row.raw['monthly_fee_id']?.toString() ??
            '';
        final recordYear =
            _intValue(row.raw['payment_year']) ??
            _intValue(row.raw['year']) ??
            _yearIn(row.month ?? row.label);
        classify(
          monthValue: row.month ?? row.label,
          status: _statusOf(row.raw, row.status),
          id: id,
          recordYear: recordYear,
          hasRecord: id.isNotEmpty,
          beforeAdmission: _isBeforeAdmission(row.raw),
        );
      }
      _classifyMonthMap(report.raw, classify);
    } catch (_) {
      // The monthly fee list below can still identify recorded months.
    }

    try {
      final historyFees = await feesFuture;
      if (historyFees == null) throw StateError('Monthly fees unavailable');
      loaded = true;
      {
        for (final fee in historyFees) {
          final feeStudent = fee.studentId?.trim() ?? '';
          final selectedName = _students
              .where((option) => option.id == studentId)
              .map((option) => option.label.trim().toLowerCase())
              .firstOrNull;
          final name = (fee.studentName ?? '').trim().toLowerCase();
          final idMatches = feeStudent.isNotEmpty && feeStudent == studentId;
          final studentFieldIsName =
              feeStudent.isNotEmpty && int.tryParse(feeStudent) == null;
          final nameMatches =
              selectedName != null &&
              selectedName.isNotEmpty &&
              ((name.isNotEmpty && name == selectedName) ||
                  (studentFieldIsName &&
                      feeStudent.toLowerCase() == selectedName));
          if (!idMatches && !nameMatches) continue;
          classify(
            monthValue: fee.month,
            status: _statusOf(fee.raw, fee.status),
            id: fee.id,
            recordYear: fee.paymentYear ?? _yearIn(fee.month),
            beforeAdmission: fee.isBeforeAdmission,
          );
        }
      }
    } catch (_) {
      // History is optional. Saving still relies on the server uniqueness check.
    }

    if (!mounted ||
        generation != _historyGeneration ||
        studentId != _studentId ||
        year != _year) {
      return;
    }
    if (!loaded) {
      setState(() {
        _historyLoading = false;
        _historyEnrollment = enrollment;
        _historyStudentCode = selectedCode;
        _historyStudentName = selectedName;
        _months.removeWhere(_isBeforeJoining);
      });
      return;
    }

    // Months up to the current month that have no payment are still due.
    final now = DateTime.now();
    final lastDueMonth = year < now.year
        ? 12
        : year == now.year
        ? now.month
        : 0;
    for (var index = 0; index < lastDueMonth; index++) {
      final month = kAdminFeeMonths[index];
      if (paid.contains(month) || cancelled.contains(month)) continue;
      if (enrollment.isOutsideMonth(
        id: studentId,
        code: selectedCode,
        name: selectedName,
        year: year,
        monthIndex: index,
      )) {
        continue;
      }
      due.add(month);
    }

    setState(() {
      _historyLoading = false;
      _historyEnrollment = enrollment;
      _historyStudentCode = selectedCode;
      _historyStudentName = selectedName;
      final dueFromRecords = widget.collectFromDues
          ? Map<String, String>.from(_pendingIds)
          : const <String, String>{};
      _paidMonths
        ..clear()
        ..addAll(paid);
      _cancelledMonths
        ..clear()
        ..addAll(cancelled)
        ..removeAll(paid);
      _dueMonths
        ..clear()
        ..addAll(due)
        ..addAll(dueFromRecords.keys);
      _pendingIds
        ..clear()
        ..addAll(dueFromRecords)
        ..addAll(pending);
      for (final month in paid) {
        _pendingIds.remove(month);
      }
      _dueMonths.removeAll(_paidMonths);
      _dueMonths.removeAll(_cancelledMonths);
      _months.removeAll(_paidMonths);
      _months.removeAll(_cancelledMonths);
      _months.removeWhere(_isBeforeJoining);
    });
  }

  /// Loads every saved monthly fee page for the selected class and year.
  Future<List<AdminMonthlyFee>> _loadHistoryFees({
    required String? classId,
    required int year,
  }) async {
    final fees = <AdminMonthlyFee>[];
    var page = 1;
    var hasMore = true;
    while (hasMore && page <= 50) {
      final result = await _service.getMonthlyFees(
        classId: classId,
        year: year,
        page: page,
      );
      fees.addAll(result.items);
      hasMore = result.hasMore && result.items.isNotEmpty;
      page++;
    }
    return fees;
  }

  void _classifyMonthMap(
    Map<String, dynamic> raw,
    void Function({
      required String? monthValue,
      required String status,
      required String id,
      int? recordYear,
      bool hasRecord,
      bool beforeAdmission,
    })
    classify,
  ) {
    final sources = <Map<String, dynamic>>[raw];
    for (final key in const ['data', 'report']) {
      final value = raw[key];
      if (value is Map) sources.add(Map<String, dynamic>.from(value));
    }
    for (final source in sources) {
      for (final key in const ['months', 'monthly_fees', 'fees']) {
        final value = source[key];
        if (value is! Map) continue;
        value.forEach((monthKey, entry) {
          if (entry is Map) {
            final map = Map<String, dynamic>.from(entry);
            final id =
                map['id']?.toString() ??
                map['monthly_fee_id']?.toString() ??
                '';
            classify(
              monthValue: map['month']?.toString() ?? monthKey.toString(),
              status: _statusOf(
                map,
                map['status']?.toString() ?? map['payment_status']?.toString(),
              ),
              id: id,
              recordYear:
                  _intValue(map['payment_year']) ?? _intValue(map['year']),
              hasRecord: id.isNotEmpty,
              beforeAdmission: _isBeforeAdmission(map),
            );
          } else if (entry != null) {
            classify(
              monthValue: monthKey.toString(),
              status: entry.toString(),
              id: '',
              hasRecord: false,
            );
          }
        });
      }
    }
  }

  String? _stringValue(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  num? _numberValue(dynamic value) {
    if (value is num) return value;
    if (value == null) return null;
    return num.tryParse(value.toString().replaceAll(',', '').trim());
  }

  int? _intValue(dynamic value) => _numberValue(value)?.toInt();

  String _formatNumber(num value) {
    return value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toString();
  }

  Future<void> _onClassChanged(String? classId) async {
    if (classId == null || classId.isEmpty) return;
    setState(() {
      _classId = classId;
      _studentId = null;
      _students = const [];
      _clearHistory();
      _partialMessage = null;
      _monthSelectionError = null;
    });
    final amount = await _provider.lookupClassAmount(classId);
    if (!mounted) return;
    _amountController.text = amount == null ? '' : _formatNumber(amount);
    final students = await _provider.loadStudentsByClass(classId);
    if (!mounted) return;
    setState(() {
      _students = students.isNotEmpty
          ? students
          : (_provider.options?.students ?? const []);
    });
  }

  Future<void> _pickPaidDate() async {
    final now = DateTime.now();
    final initial = DateTime.tryParse(_paidDate ?? '') ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => _paidDate = adminIsoDate(picked));
    }
  }

  void _appendPaymentMethod(String method) {
    var current = _notesController.text;
    for (final existing in const ['Cash', 'bKash', 'Nagad']) {
      current = current.replaceAll(
        RegExp('(^|\\s·\\s)$existing(?=\\s·\\s|\$)'),
        '',
      );
    }
    current = current
        .replaceAll(RegExp(r'^\s*·\s*|\s*·\s*$'), '')
        .replaceAll(RegExp(r'\s*·\s*·\s*'), ' · ')
        .trim();
    final next = current.isEmpty ? method : '$current · $method';
    _notesController.text = next;
  }

  void _toggleMonth(String month) {
    final l10n = AppLocalizations.of(context)!;
    if (_paidMonths.contains(month) && !_isEditing) {
      showAdminSnack(context, l10n.translate('admin_month_already_paid'));
      return;
    }
    if (_cancelledMonths.contains(month) && !_isEditing) {
      showAdminSnack(context, l10n.translate('admin_month_already_recorded'));
      return;
    }
    setState(() {
      _monthSelectionError = null;
      _partialMessage = null;
      if (_fieldErrors.containsKey('month')) {
        _fieldErrors = Map<String, List<String>>.from(_fieldErrors)
          ..remove('month');
      }
      if (_isEditing) {
        _months
          ..clear()
          ..add(month);
      } else if (_months.contains(month)) {
        _months.remove(month);
      } else {
        _months.add(month);
      }
    });
  }

  String _monthNames(AppLocalizations l10n, List<String> months) {
    return months.map((month) => adminMonthLabel(l10n, month)).join(', ');
  }

  String _partialSaveMessage(
    AppLocalizations l10n, {
    required List<String> saved,
    required String failedMonth,
    required List<String> unsent,
    String? reason,
  }) {
    final parts = <String>[
      if (saved.length == 1)
        l10n
            .translate('admin_fee_month_was_saved')
            .replaceAll('{months}', _monthNames(l10n, saved)),
      if (saved.length > 1)
        l10n
            .translate('admin_fee_months_were_saved')
            .replaceAll('{months}', _monthNames(l10n, saved)),
      l10n
          .translate('admin_fee_month_could_not_save')
          .replaceAll('{month}', adminMonthLabel(l10n, failedMonth)),
      if (unsent.length == 1)
        l10n
            .translate('admin_fee_month_still_selected')
            .replaceAll('{months}', _monthNames(l10n, unsent)),
      if (unsent.length > 1)
        l10n
            .translate('admin_fee_months_still_selected')
            .replaceAll('{months}', _monthNames(l10n, unsent)),
      if (reason != null && reason.trim().isNotEmpty) reason.trim(),
    ];
    return parts.join(' ');
  }

  void _scrollToMonths() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _monthSectionKey.currentContext;
      if (target == null || !mounted) return;
      Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 250),
        alignment: 0.05,
      );
    });
  }

  Future<void> _save() async {
    if (_savingBatch || _provider.isSaving) return;
    setState(() {
      _fieldErrors = const {};
      _monthSelectionError = null;
    });
    final l10n = AppLocalizations.of(context)!;
    if (_classId == null || _classId!.isEmpty) {
      showAdminSnack(context, l10n.translate('admin_class_required'));
      return;
    }
    if (_studentId == null || _studentId!.isEmpty) {
      showAdminSnack(context, l10n.translate('admin_student_required'));
      return;
    }
    if (_months.isEmpty) {
      setState(() {
        _monthSelectionError = l10n.translate(
          'admin_select_at_least_one_month',
        );
      });
      _scrollToMonths();
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final amount = _numberValue(_amountController.text);
    if (amount == null || amount < 0) {
      showAdminSnack(context, l10n.translate('admin_amount_required'));
      return;
    }
    final discount = _numberValue(_discountController.text) ?? 0;
    if (discount < 0 || discount > amount) {
      showAdminSnack(context, l10n.translate('admin_discount_invalid'));
      return;
    }
    if (_status == 'paid' && (_paidDate ?? '').trim().isEmpty) {
      showAdminSnack(context, l10n.translate('admin_paid_date_required'));
      return;
    }
    final selected = _selectedMonths;
    if (selected.isEmpty) {
      setState(() {
        _monthSelectionError = l10n.translate(
          'admin_select_at_least_one_month',
        );
      });
      _scrollToMonths();
      return;
    }
    setState(() {
      _savingBatch = true;
      _partialMessage = null;
    });
    final saved = <String>[];
    String? failedMonth;
    AdminMutationResult? lastResult;
    for (final month in selected) {
      final pendingId = _isEditing ? null : _pendingIds[month];
      final result = await _provider.save(
        studentId: _studentId!,
        year: _year,
        month: month,
        amount: amount,
        discount: discount,
        status: widget.collectFromDues ? 'paid' : _status,
        paidDate: (widget.collectFromDues || _status == 'paid')
            ? (_paidDate ?? adminIsoDate(DateTime.now()))
            : null,
        notes: _notesController.text,
        updateId: pendingId,
      );
      if (result == null) {
        failedMonth = month;
        _fieldErrors = _provider.fieldErrors;
        if (_fieldErrors.containsKey('discount') ||
            _fieldErrors.containsKey('notes')) {
          _showMoreDetails = true;
        }
        break;
      }
      saved.add(month);
      lastResult = result;
      final receiptId = _receiptId(result);
      if (receiptId != null) _savedReceiptIds.add(receiptId);
      if (_isEditing) break;
    }
    if (!mounted) return;
    if (failedMonth != null) {
      final unsent = selected
          .where((month) => !saved.contains(month) && month != failedMonth)
          .toList();
      final monthError = _serverError('month');
      final serverError = (_provider.saveError ?? '').trim();
      final visibleFieldErrors = <String>{
        for (final field in const [
          'class_id',
          'student_id',
          'payment_year',
          'year',
          'amount',
          'discount',
          'notes',
          'status',
          'paid_date',
        ])
          if (_serverError(field) != null) _serverError(field)!.trim(),
      };
      String? reason;
      final localizedServer = serverError.isEmpty
          ? ''
          : localizeAdminError(context, serverError);
      if (monthError != null &&
          monthError.trim().isNotEmpty &&
          monthError.trim() != localizedServer) {
        reason = monthError.trim();
      } else if (localizedServer.isNotEmpty &&
          !visibleFieldErrors.contains(localizedServer) &&
          !visibleFieldErrors.contains(serverError)) {
        reason = localizedServer;
      }
      setState(() {
        _savingBatch = false;
        _months.removeAll(saved);
        for (final month in saved) {
          _pendingIds.remove(month);
          _dueMonths.remove(month);
          if (_status == 'paid' || widget.collectFromDues) {
            _paidMonths.add(month);
          } else if (_status == 'cancelled') {
            _cancelledMonths.add(month);
          } else {
            _dueMonths.add(month);
          }
        }
        _partialMessage = _partialSaveMessage(
          l10n,
          saved: saved,
          failedMonth: failedMonth!,
          unsent: unsent,
          reason: reason,
        );
        // The month failure is described in the message under the month grid.
        if (_fieldErrors.containsKey('month')) {
          _fieldErrors = Map<String, List<String>>.from(_fieldErrors)
            ..remove('month');
        }
      });
      _formKey.currentState?.validate();
      _scrollToMonths();
      return;
    }
    setState(() => _savingBatch = false);
    if (lastResult != null) {
      await _showSavedReceipt(l10n, lastResult);
      if (mounted) Navigator.of(context).pop(true);
    }
  }

  String? _receiptId(AdminMutationResult result) {
    final payload = result.payload;
    for (final key in const ['monthly_fee_id', 'finance_id', 'receipt_id']) {
      final value = payload[key]?.toString().trim() ?? '';
      if (value.isNotEmpty) return value;
    }
    for (final key in const ['monthly_fee', 'finance', 'receipt']) {
      final nested = payload[key];
      if (nested is Map) {
        final value = nested['id']?.toString().trim() ?? '';
        if (value.isNotEmpty) return value;
      }
    }
    final id = result.id?.trim() ?? '';
    return id.isEmpty ? null : id;
  }

  Future<void> _showSavedReceipt(
    AppLocalizations l10n,
    AdminMutationResult result,
  ) async {
    final ids = [..._savedReceiptIds];
    if (ids.isEmpty) {
      final id = _receiptId(result);
      if (id != null) ids.add(id);
    }
    await guardAdminBottomSheet(
      () => showModalBottomSheet<void>(
        context: context,
        backgroundColor: AppColors.surfaceOf(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        builder: (sheetContext) {
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 24.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    result.message?.trim().isNotEmpty == true
                        ? result.message!.trim()
                        : l10n.translate('admin_fee_saved'),
                    style: TextStyle(
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.inkOf(sheetContext),
                    ),
                  ),
                  if (ids.isNotEmpty) ...[
                    SizedBox(height: 16.h),
                    CustomButton(
                      text: l10n.translate('admin_view_receipt'),
                      icon: Icons.receipt_long_outlined,
                      onPressed: () async {
                        await Navigator.of(sheetContext).push<void>(
                          MaterialPageRoute(
                            builder: (_) => AdminMonthlyFeeReceiptScreen(
                              session: widget.session,
                              feeId: ids.last,
                              service: _service,
                            ),
                          ),
                        );
                      },
                    ),
                    SizedBox(height: 8.h),
                    CustomButton(
                      text: l10n.translate('admin_share_receipt'),
                      icon: Icons.share_outlined,
                      isOutlined: true,
                      onPressed: () async {
                        final lines = <String>[];
                        for (final id in ids) {
                          try {
                            final fee = await _service.getMonthlyFee(id);
                            lines.add(
                              monthlyFeeShareText(
                                l10n,
                                fee,
                                widget.session.school.name,
                                showAmounts: widget.session.canSeeFinance,
                              ),
                            );
                          } catch (_) {}
                        }
                        if (!sheetContext.mounted) return;
                        if (lines.isEmpty) {
                          showAdminSnack(
                            sheetContext,
                            l10n.translate('admin_unexpected_error'),
                          );
                          return;
                        }
                        await shareAdminText(
                          sheetContext,
                          lines.join('\n\n'),
                          copiedMessage: l10n.translate(
                            'admin_fee_receipt_copied',
                          ),
                        );
                      },
                    ),
                  ],
                  SizedBox(height: 8.h),
                  TextButton(
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    child: Text(l10n.translate('done')),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canAdd = _isEditing
        ? canManageFees(_policy, AdminAction.edit)
        : canManageFees(_policy, AdminAction.create);
    return ChangeNotifierProvider<AdminMonthlyFeeFormProvider>.value(
      value: _provider,
      child: Consumer<AdminMonthlyFeeFormProvider>(
        builder: (context, provider, _) {
          final showForm =
              (provider.isInitialized || provider.hasError) &&
              !(provider.hasError && provider.options == null) &&
              canAdd;
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: Column(
              children: [
                CustomAppBar(
                  title: l10n.translate(
                    _isEditing ? 'admin_edit_fee' : 'admin_record_fee',
                  ),
                ),
                Expanded(
                  child: !provider.isInitialized && !provider.hasError
                      ? Center(child: LoadingShimmer.list())
                      : provider.hasError && provider.options == null
                      ? ErrorState(
                          message: localizeAdminError(
                            context,
                            provider.errorMessage ??
                                l10n.translate('admin_unexpected_error'),
                          ),
                          onRetry: () async {
                            _prefilled = false;
                            await provider.retry();
                            await _applyPrefill();
                          },
                        )
                      : !canAdd
                      ? EmptyState(
                          icon: Icons.lock_outline,
                          message: l10n.translate('admin_permission_denied'),
                        )
                      : _form(context, provider, l10n),
                ),
              ],
            ),
            bottomNavigationBar: showForm
                ? _saveBar(context, provider, l10n)
                : null,
          );
        },
      ),
    );
  }

  Widget _saveBar(
    BuildContext context,
    AdminMonthlyFeeFormProvider provider,
    AppLocalizations l10n,
  ) {
    final selected = _selectedMonths;
    final amount = _numberValue(_amountController.text);
    final discount = _numberValue(_discountController.text) ?? 0;
    final perMonth = amount == null
        ? null
        : (amount - discount).clamp(0, amount < 0 ? 0 : amount);
    final total = perMonth == null ? null : perMonth * selected.length;
    final summary = <String>[
      if (selected.isNotEmpty)
        l10n
            .translate(
              selected.length == 1
                  ? 'admin_fee_selected_month_count'
                  : 'admin_fee_selected_months_count',
            )
            .replaceAll('{count}', '${selected.length}'),
      if (selected.isNotEmpty && total != null && widget.session.canSeeFinance)
        '${l10n.translate('admin_fee_payable_total')}: ${adminMoney(total)}',
    ];
    return Material(
      color: AppColors.surfaceOf(context),
      child: SafeArea(
        top: false,
        child: Container(
          padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 12.h),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.borderOf(context))),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (summary.isNotEmpty) ...[
                Text(
                  summary.join(' · '),
                  key: const Key('fee-selection-summary'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkOf(context),
                  ),
                ),
                SizedBox(height: 8.h),
              ],
              CustomButton(
                text: l10n.translate('save'),
                icon: Icons.check_rounded,
                isLoading: provider.isSaving || _savingBatch,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Padding(
      padding: EdgeInsets.only(left: 4.w, bottom: 8.h),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13.sp,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
          color: AppColors.mutedOf(context),
        ),
      ),
    );
  }

  Widget _inlineError(String message, {Key? key}) {
    return Padding(
      padding: EdgeInsets.only(top: 8.h),
      child: Row(
        key: key,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 16.sp,
            color: AppColors.error,
          ),
          SizedBox(width: 6.w),
          Expanded(
            child: Text(
              message,
              style: TextStyle(fontSize: 12.sp, color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  List<int> _yearChoices() {
    final current = DateTime.now().year;
    var first = current - 5;
    var last = current + 1;
    if (first < 2020) first = 2020;
    if (last > 2099) last = 2099;
    final years = [for (var year = first; year <= last; year++) year];
    if (!years.contains(_year) && _year >= 2020 && _year <= 2099) {
      years.add(_year);
    } else if (!years.contains(_year)) {
      years.add(_year);
    }
    years.sort();
    return years;
  }

  Widget _monthGrid(BuildContext context, AppLocalizations l10n) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final spacing = 8.w;
        final width = (constraints.maxWidth - spacing * 2) / 3;
        return Wrap(
          spacing: spacing,
          runSpacing: 8.h,
          children: [
            for (final month in _visibleMonths)
              SizedBox(width: width, child: _monthTile(context, l10n, month)),
          ],
        );
      },
    );
  }

  Widget _monthTile(BuildContext context, AppLocalizations l10n, String month) {
    final paid = !_isEditing && _paidMonths.contains(month);
    final cancelled = !_isEditing && _cancelledMonths.contains(month);
    final due =
        !_isEditing && !paid && !cancelled && _dueMonths.contains(month);
    final selected = _months.contains(month) && !paid && !cancelled;
    final unavailable = paid || cancelled;

    final Color background;
    final Color border;
    final Color foreground;
    if (selected && due) {
      background = AppColors.error;
      border = AppColors.error;
      foreground = AppColors.onPrimary;
    } else if (selected) {
      background = AppColors.primary;
      border = AppColors.primary;
      foreground = AppColors.onPrimary;
    } else if (unavailable) {
      background = AppColors.borderOf(context).withValues(alpha: 0.45);
      border = AppColors.borderOf(context);
      foreground = AppColors.mutedOf(context);
    } else if (due) {
      background = AppColors.error.withValues(alpha: 0.10);
      border = AppColors.error.withValues(alpha: 0.55);
      foreground = AppColors.error;
    } else {
      background = AppColors.surfaceOf(context);
      border = AppColors.borderOf(context);
      foreground = AppColors.inkOf(context);
    }

    String? statusLabel;
    IconData? statusIcon;
    if (paid) {
      statusLabel = l10n.translate('admin_paid');
      statusIcon = Icons.check_circle_rounded;
    } else if (cancelled) {
      statusLabel = l10n.translate('admin_fee_month_recorded');
      statusIcon = Icons.block_rounded;
    } else if (due) {
      statusLabel = l10n.translate('admin_fee_month_due');
    }

    final monthLabel = adminMonthLabel(l10n, month);
    return Semantics(
      button: true,
      enabled: !unavailable,
      selected: selected,
      label: statusLabel == null ? monthLabel : '$monthLabel, $statusLabel',
      child: Material(
        key: Key('fee-month-$month'),
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
          side: BorderSide(color: border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _toggleMonth(month),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: 54.h),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 8.h),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    monthLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: selected || due
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: foreground,
                      decoration: unavailable
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                      decorationColor: foreground,
                    ),
                  ),
                  if (statusLabel != null) ...[
                    SizedBox(height: 2.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (statusIcon != null) ...[
                          Icon(statusIcon, size: 12.sp, color: foreground),
                          SizedBox(width: 3.w),
                        ],
                        Flexible(
                          child: Text(
                            statusLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w600,
                              color: foreground,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _legendItem(
    BuildContext context, {
    required Color color,
    required String label,
    IconData? icon,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null)
          Icon(icon, size: 14.sp, color: color)
        else
          Container(
            width: 10.w,
            height: 10.w,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3.r),
            ),
          ),
        SizedBox(width: 5.w),
        Text(
          label,
          style: TextStyle(fontSize: 12.sp, color: AppColors.mutedOf(context)),
        ),
      ],
    );
  }

  Widget _form(
    BuildContext context,
    AdminMonthlyFeeFormProvider provider,
    AppLocalizations l10n,
  ) {
    final classes = provider.options?.classes ?? const <AdminOption>[];
    final years = _yearChoices();
    final monthError = _monthSelectionError ?? _serverError('month');
    final showPaidDate = widget.collectFromDues || _status == 'paid';
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        controller: _scrollController,
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _sectionTitle(context, l10n.translate('admin_fee_section_student')),
            AdminFormCard(
              children: [
                AdminFormDropdown<String>(
                  label: l10n.translate('admin_class_batch'),
                  value: _classId,
                  hint: l10n.translate('admin_select_class'),
                  items: classes
                      .map(
                        (option) => DropdownMenuItem<String>(
                          value: option.id,
                          child: Text(
                            option.label,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (value) => _onClassChanged(value),
                  validator: (value) =>
                      _serverError('class_id') ??
                      (value == null || value.isEmpty
                          ? l10n.translate('admin_class_required')
                          : null),
                ),
                SizedBox(height: 16.h),
                AdminFormDropdown<String>(
                  label: l10n.translate('admin_student'),
                  value: _studentId,
                  hint: l10n.translate('admin_select_student'),
                  items: _students
                      .map(
                        (option) => DropdownMenuItem<String>(
                          value: option.id,
                          child: Text(
                            option.subtitle == null
                                ? option.label
                                : '${option.label} · ${option.subtitle}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (value) {
                    setState(() {
                      _studentId = value;
                      _clearHistory();
                      _partialMessage = null;
                      _monthSelectionError = null;
                    });
                    _loadStudentHistory();
                  },
                  validator: (value) =>
                      _serverError('student_id') ??
                      (value == null || value.isEmpty
                          ? l10n.translate('admin_student_required')
                          : null),
                ),
                if (_classId != null &&
                    _classId!.isNotEmpty &&
                    _students.isEmpty &&
                    !provider.isLoadingForm)
                  Padding(
                    padding: EdgeInsets.only(top: 8.h),
                    child: Text(
                      l10n.translate('admin_no_students_found'),
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppColors.mutedOf(context),
                      ),
                    ),
                  ),
                SizedBox(height: 16.h),
                AdminFormDropdown<int>(
                  label: l10n.translate('admin_payment_year'),
                  value: _year,
                  items: years
                      .map(
                        (year) => DropdownMenuItem<int>(
                          value: year,
                          child: Text('$year'),
                        ),
                      )
                      .toList(growable: false),
                  validator: (_) =>
                      _serverError('payment_year') ?? _serverError('year'),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _year = value;
                        _clearHistory();
                        _partialMessage = null;
                      });
                      _loadStudentHistory();
                    }
                  },
                ),
              ],
            ),
            SizedBox(height: 18.h),
            KeyedSubtree(
              key: _monthSectionKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _sectionTitle(
                    context,
                    l10n.translate('admin_fee_section_months'),
                  ),
                  AdminFormCard(
                    children: [
                      AdminLabeledField(
                        label: l10n.translate('admin_select_months'),
                        child: _historyLoading
                            ? const Padding(
                                key: ValueKey('admin_fee_months_loading'),
                                padding: EdgeInsets.symmetric(vertical: 24),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            : _monthGrid(context, l10n),
                      ),
                      if (!_isEditing) ...[
                        SizedBox(height: 12.h),
                        Wrap(
                          spacing: 14.w,
                          runSpacing: 6.h,
                          children: [
                            _legendItem(
                              context,
                              color: AppColors.mutedOf(context),
                              icon: Icons.check_circle_rounded,
                              label: l10n.translate('admin_paid'),
                            ),
                            _legendItem(
                              context,
                              color: AppColors.error,
                              label: l10n.translate('admin_fee_month_due'),
                            ),
                            if (_cancelledMonths.isNotEmpty)
                              _legendItem(
                                context,
                                color: AppColors.mutedOf(context),
                                icon: Icons.block_rounded,
                                label: l10n.translate(
                                  'admin_fee_month_recorded',
                                ),
                              ),
                          ],
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          l10n.translate('admin_fee_month_legend'),
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: AppColors.mutedOf(context),
                          ),
                        ),
                      ],
                      if (monthError != null)
                        _inlineError(
                          monthError,
                          key: const Key('fee-month-error'),
                        ),
                      if (_partialMessage != null) ...[
                        SizedBox(height: 12.h),
                        Container(
                          key: const Key('fee-partial-message'),
                          padding: EdgeInsets.all(12.w),
                          decoration: BoxDecoration(
                            color: AppColors.warningContainerOf(context),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                size: 18.sp,
                                color: AppColors.onWarningContainerOf(context),
                              ),
                              SizedBox(width: 8.w),
                              Expanded(
                                child: Text(
                                  _partialMessage!,
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    height: 1.4,
                                    color: AppColors.onWarningContainerOf(
                                      context,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 18.h),
            _sectionTitle(context, l10n.translate('admin_fee_section_payment')),
            AdminFormCard(
              children: [
                CustomTextField(
                  label: l10n.translate('admin_amount'),
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (value) {
                    final amount = _numberValue(value);
                    final server = _serverError('amount');
                    if (server != null) return server;
                    if (amount == null || amount < 0) {
                      return l10n.translate('admin_amount_required');
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16.h),
                if (widget.collectFromDues)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 10.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.secondaryContainer.withValues(
                        alpha: Theme.of(context).brightness == Brightness.dark
                            ? 0.18
                            : 0.7,
                      ),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline_rounded,
                          size: 18.sp,
                          color: AppColors.primary,
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            l10n.translate('admin_dues_marked_paid'),
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: AppColors.inkOf(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  AdminLabeledField(
                    label: l10n.translate('admin_monthly_fee_status'),
                    child: Wrap(
                      spacing: 8.w,
                      runSpacing: 8.h,
                      children: [
                        for (final status in const [
                          'paid',
                          'pending',
                          'cancelled',
                        ])
                          AppFilterChip(
                            label: adminFeeStatusLabel(l10n, status),
                            selected: _status == status,
                            onTap: () {
                              setState(() {
                                _status = status;
                                if (status == 'paid' && _paidDate == null) {
                                  _paidDate = adminIsoDate(DateTime.now());
                                }
                              });
                            },
                          ),
                      ],
                    ),
                  ),
                if (!widget.collectFromDues && _serverError('status') != null)
                  _inlineError(
                    _serverError('status')!,
                    key: const Key('fee-status-error'),
                  ),
                if (showPaidDate) ...[
                  SizedBox(height: 16.h),
                  AdminLabeledField(
                    label: l10n.translate('admin_paid_date'),
                    child: OutlinedButton.icon(
                      onPressed: _pickPaidDate,
                      icon: const Icon(Icons.calendar_today_outlined),
                      label: Text(
                        (_paidDate ?? '').isEmpty
                            ? l10n.translate('admin_date')
                            : adminDateDisplay(_paidDate),
                      ),
                    ),
                  ),
                  if (_serverError('paid_date') != null)
                    _inlineError(
                      _serverError('paid_date')!,
                      key: const Key('fee-paid-date-error'),
                    ),
                ],
                SizedBox(height: 16.h),
                AdminLabeledField(
                  label: l10n.translate('admin_payment_method'),
                  child: Wrap(
                    spacing: 8.w,
                    runSpacing: 8.h,
                    children: [
                      for (final entry in const [
                        ('admin_cash', 'Cash'),
                        ('admin_bkash', 'bKash'),
                        ('admin_nagad', 'Nagad'),
                      ])
                        AppFilterChip(
                          label: l10n.translate(entry.$1),
                          selected: _notesController.text.contains(entry.$2),
                          onTap: () {
                            setState(() => _appendPaymentMethod(entry.$2));
                          },
                        ),
                    ],
                  ),
                ),
                SizedBox(height: 8.h),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () =>
                        setState(() => _showMoreDetails = !_showMoreDetails),
                    icon: Icon(
                      _showMoreDetails
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                    ),
                    label: Text(l10n.translate('admin_more_details')),
                  ),
                ),
                if (_showMoreDetails) ...[
                  CustomTextField(
                    label: l10n.translate('admin_discount'),
                    controller: _discountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    hint: '0',
                    validator: (value) {
                      final server = _serverError('discount');
                      if (server != null) return server;
                      if ((value ?? '').trim().isEmpty) return null;
                      final discount = _numberValue(value);
                      final amount = _numberValue(_amountController.text);
                      if (discount == null ||
                          discount < 0 ||
                          (amount != null && discount > amount)) {
                        return l10n.translate('admin_discount_invalid');
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 16.h),
                  CustomTextField(
                    label: l10n.translate('admin_notes_optional'),
                    hint: l10n.translate('admin_fee_notes_hint'),
                    controller: _notesController,
                    maxLines: 2,
                    maxLength: 500,
                    validator: (_) => _serverError('notes'),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
