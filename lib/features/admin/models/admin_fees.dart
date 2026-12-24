import 'dart:math' as math;

import 'admin_form_models.dart';
import 'admin_json.dart';

class AdminFeeLine {
  final String? feeTypeId;
  final String? feeTypeName;
  final num amount;

  const AdminFeeLine({this.feeTypeId, this.feeTypeName, this.amount = 0});

  factory AdminFeeLine.fromJson(dynamic value) {
    final root = AdminJson.map(value);
    final feeType = root['fee_type'] is Map
        ? AdminJson.map(root['fee_type'])
        : root['feeType'] is Map
        ? AdminJson.map(root['feeType'])
        : const <String, dynamic>{};
    final rawTypeId = AdminJson.firstValue(root, const [
      'fee_type_id',
      'feeTypeId',
    ]);
    final rawTypeValue = root['fee_type'] ?? root['feeType'];
    return AdminFeeLine(
      feeTypeId:
          (rawTypeId == null ? null : AdminJson.string(rawTypeId)) ??
          AdminJson.firstString(feeType, const ['id']) ??
          (int.tryParse(rawTypeValue?.toString() ?? '') != null
              ? rawTypeValue.toString()
              : null),
      feeTypeName:
          AdminJson.firstString(root, const [
            'fee_type_name',
            'feeTypeName',
            'fee_type',
            'feeType',
            'name',
            'title',
          ]) ??
          AdminJson.firstString(feeType, const ['name', 'title']),
      amount:
          AdminJson.number(
            AdminJson.firstValue(root, const [
              'amount',
              'fee_amount',
              'feeAmount',
              'price',
            ]),
          ) ??
          0,
    );
  }
}

String _normalizeStatus(String? value) {
  final normalized = (value ?? '').trim().toLowerCase();
  return normalized.isEmpty ? 'pending' : normalized;
}

class AdminMonthlyFee {
  final String id;
  final String? studentId;
  final String? studentName;
  final String? classId;
  final String? className;
  final String? rollNo;
  final String? parentPhone;
  final String? month;
  final int? paymentYear;
  final num amount;
  final num discount;
  final String status;
  final String? paidDate;
  final String? notes;
  final Map<String, dynamic> raw;

  const AdminMonthlyFee({
    required this.id,
    this.studentId,
    this.studentName,
    this.classId,
    this.className,
    this.rollNo,
    this.parentPhone,
    this.month,
    this.paymentYear,
    this.amount = 0,
    this.discount = 0,
    this.status = 'pending',
    this.paidDate,
    this.notes,
    this.raw = const {},
  });

  num get payable => math.max(amount - discount, 0);
  bool get isPaid => status == 'paid';
  bool get isPending =>
      status == 'pending' ||
      status == 'unpaid' ||
      status == 'unbilled' ||
      status == 'due';
  bool get isCancelled => status == 'cancelled';
  bool get isBeforeAdmission {
    final value = raw['before_admission'];
    if (value == true || value == 1) return true;
    final text = value?.toString().trim().toLowerCase() ?? '';
    return text == 'true' || text == '1';
  }

  factory AdminMonthlyFee.fromJson(dynamic value) {
    final payload = AdminJson.map(value);
    final root = payload['data'] is Map
        ? AdminJson.map(payload['data'])
        : payload;
    final rawFee = root['monthly_fee'] is Map
        ? AdminJson.map(root['monthly_fee'])
        : root['monthlyFee'] is Map
        ? AdminJson.map(root['monthlyFee'])
        : root;
    final studentRaw = _firstNonEmptyMap([rawFee, root], const ['student']);
    final userRaw = AdminJson.firstMap(studentRaw, const ['user', 'account']);
    final parentRaw = _firstNonEmptyMap(
      [studentRaw, rawFee, root],
      const ['parent', 'guardian'],
    );
    final classRaw = _firstNonEmptyMap(
      [studentRaw, rawFee, root],
      const ['class', 'school_class', 'batch', 'class_batch'],
    );
    final yearValue = AdminJson.firstValue(rawFee, const [
      'payment_year',
      'year',
    ]);
    // Unpaid rows list students. Their `id` is the student id, `student_id`
    // is the public student code, and `monthly_fee_id` is null when unbilled.
    final isUnpaidStudentRow =
        rawFee.containsKey('monthly_fee_id') &&
        rawFee.containsKey('student_id') &&
        rawFee['student'] is! String &&
        rawFee['student'] is! Map;
    final unpaidFeeId = AdminJson.firstString(rawFee, const ['monthly_fee_id']);
    final rowId =
        AdminJson.firstString(rawFee, const ['id', 'monthlyFeeId']) ??
        AdminJson.firstString(root, const ['id', 'monthly_fee_id']);

    return AdminMonthlyFee(
      id: isUnpaidStudentRow
          ? (unpaidFeeId ?? (rowId == null ? '' : 'student-$rowId'))
          : AdminJson.firstString(rawFee, const [
                  'id',
                  'monthly_fee_id',
                  'monthlyFeeId',
                ]) ??
                AdminJson.firstString(root, const ['id', 'monthly_fee_id']) ??
                '',
      studentId: isUnpaidStudentRow
          ? (rowId ??
                AdminJson.firstString(rawFee, const [
                  'student_id',
                  'studentId',
                ]))
          : AdminJson.firstString(rawFee, const ['student_id', 'studentId']) ??
                AdminJson.firstString(studentRaw, const ['id']) ??
                _nestedId(rawFee['student']),
      studentName:
          AdminJson.firstString(rawFee, const [
            'student_name',
            'studentName',
          ]) ??
          AdminJson.firstString(studentRaw, const [
            'name',
            'student_name',
            'full_name',
          ]) ??
          AdminJson.firstString(userRaw, const ['name']) ??
          (rawFee['student'] is String &&
                  (rawFee['student'] as String).trim().isNotEmpty
              ? (rawFee['student'] as String).trim()
              : null) ??
          (isUnpaidStudentRow
              ? AdminJson.firstString(rawFee, const ['name'])
              : null),
      classId:
          AdminJson.firstString(rawFee, const [
            'class_id',
            'classId',
            'batch_id',
          ]) ??
          AdminJson.firstString(studentRaw, const [
            'class_id',
            'classId',
            'batch_id',
          ]) ??
          AdminJson.firstString(classRaw, const ['id']) ??
          _nestedId(rawFee['class']),
      className:
          AdminJson.firstString(rawFee, const [
            'class_name',
            'className',
            'batch_name',
          ]) ??
          AdminJson.firstString(studentRaw, const [
            'class_name',
            'className',
            'batch_name',
          ]) ??
          AdminJson.firstString(classRaw, const ['name', 'title', 'label']) ??
          (rawFee['class'] is String &&
                  (rawFee['class'] as String).trim().isNotEmpty
              ? (rawFee['class'] as String).trim()
              : null),
      rollNo:
          AdminJson.firstString(rawFee, const ['roll_no', 'rollNo', 'roll']) ??
          AdminJson.firstString(studentRaw, const [
            'roll_no',
            'rollNo',
            'roll',
          ]),
      parentPhone:
          AdminJson.firstString(rawFee, const [
            'parent_phone',
            'guardian_phone',
            'phone',
          ]) ??
          AdminJson.firstString(studentRaw, const [
            'parent_phone',
            'guardian_phone',
            'phone',
          ]) ??
          AdminJson.firstString(parentRaw, const [
            'phone',
            'parent_phone',
            'phone_number',
            'mobile',
          ]),
      month:
          AdminJson.firstString(rawFee, const [
            'month',
            'month_name',
            'payment_month',
          ]) ??
          AdminJson.firstString(root, const ['month', 'month_name']),
      paymentYear:
          AdminJson.integer(yearValue) ??
          AdminJson.integer(
            AdminJson.firstValue(root, const ['payment_year', 'year']),
          ),
      amount:
          AdminJson.number(
            AdminJson.firstValue(rawFee, const [
              'amount',
              'monthly_fee_amount',
              'fee_amount',
              'payable_amount',
            ]),
          ) ??
          0,
      discount:
          AdminJson.number(
            AdminJson.firstValue(rawFee, const ['discount', 'discount_amount']),
          ) ??
          0,
      status: _normalizeStatus(
        AdminJson.firstString(rawFee, const ['status', 'payment_status']),
      ),
      paidDate: AdminJson.firstString(rawFee, const [
        'paid_date',
        'payment_date',
        'paid_at',
      ]),
      notes: AdminJson.firstString(rawFee, const ['notes', 'note']),
      raw: root.isEmpty ? rawFee : root,
    );
  }

  static List<AdminMonthlyFee> listFromPayload(dynamic payload) {
    final root = payload is Map ? AdminJson.map(payload) : <String, dynamic>{};
    for (final key in const [
      'monthly_fees',
      'monthlyFees',
      'unpaid_fees',
      'unpaid_monthly_fees',
      'dues',
      'students',
      'fees',
      'items',
      'records',
      'results',
      'data',
    ]) {
      final value = root[key];
      if (value is List) {
        return value
            .whereType<Map>()
            .map(AdminMonthlyFee.fromJson)
            .toList(growable: false);
      }
      if (value is Map) {
        final nested = AdminJson.map(value);
        for (final nestedKey in const [
          'data',
          'items',
          'monthly_fees',
          'monthlyFees',
          'unpaid_fees',
          'dues',
          'students',
          'records',
          'results',
        ]) {
          final nestedValue = nested[nestedKey];
          if (nestedValue is List) {
            return nestedValue
                .whereType<Map>()
                .map(AdminMonthlyFee.fromJson)
                .toList(growable: false);
          }
        }
      }
    }
    if (payload is List) {
      return payload
          .whereType<Map>()
          .map(AdminMonthlyFee.fromJson)
          .toList(growable: false);
    }
    return const [];
  }

  static String? _nestedId(dynamic value) {
    if (value is Map) {
      final id = AdminJson.idOf(value);
      return id.isEmpty ? null : id;
    }
    if (value is num) return value.toString();
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isNotEmpty && int.tryParse(trimmed) != null) return trimmed;
    }
    return null;
  }

  static Map<String, dynamic> _firstNonEmptyMap(
    List<Map<String, dynamic>> sources,
    List<String> keys,
  ) {
    for (final source in sources) {
      final map = AdminJson.firstMap(source, keys);
      if (map.isNotEmpty) return map;
    }
    return const {};
  }
}

/// Current-month monthly-fee summary returned beside the fee list.
///
/// These figures stay on the current month even when the list filters change.
class AdminMonthlyFeeMonthSummary {
  final String? currentMonth;
  final int? totalCount;
  final int? paidCount;
  final int? pendingCount;
  final int? unbilledCount;
  final num? paidAmount;
  final num? pendingAmount;
  final num? unbilledAmount;
  final num? discountTotal;

  const AdminMonthlyFeeMonthSummary({
    this.currentMonth,
    this.totalCount,
    this.paidCount,
    this.pendingCount,
    this.unbilledCount,
    this.paidAmount,
    this.pendingAmount,
    this.unbilledAmount,
    this.discountTotal,
  });

  bool get hasValue =>
      paidAmount != null ||
      pendingAmount != null ||
      unbilledAmount != null ||
      totalCount != null ||
      discountTotal != null;

  /// Paid monthly fees for the current month.
  num get collected => paidAmount ?? 0;

  /// Pending records plus students with no fee record yet.
  num get stillDue => (pendingAmount ?? 0) + (unbilledAmount ?? 0);

  /// Collected plus still due for the current month.
  num get totalToCollect => collected + stillDue;

  /// Saved fee records for the current month.
  int get recordsCreated => totalCount ?? 0;

  factory AdminMonthlyFeeMonthSummary.fromPayload(dynamic payload) {
    final root = payload is Map ? AdminJson.map(payload) : <String, dynamic>{};
    final data = root['data'] is Map
        ? AdminJson.map(root['data'])
        : const <String, dynamic>{};
    final totals = AdminJson.firstMap(root, const [
      'currentMonthTotals',
      'current_month_totals',
    ]);
    final nested = totals.isNotEmpty
        ? totals
        : AdminJson.firstMap(data, const [
            'currentMonthTotals',
            'current_month_totals',
          ]);
    if (nested.isEmpty) return const AdminMonthlyFeeMonthSummary();
    return AdminMonthlyFeeMonthSummary(
      currentMonth:
          AdminJson.firstString(root, const [
            'currentMonth',
            'current_month',
          ]) ??
          AdminJson.firstString(data, const ['currentMonth', 'current_month']),
      totalCount: AdminJson.integer(
        AdminJson.firstValue(nested, const ['total_count', 'totalCount']),
      ),
      paidCount: AdminJson.integer(
        AdminJson.firstValue(nested, const ['paid_count', 'paidCount']),
      ),
      pendingCount: AdminJson.integer(
        AdminJson.firstValue(nested, const ['pending_count', 'pendingCount']),
      ),
      unbilledCount: AdminJson.integer(
        AdminJson.firstValue(nested, const ['unbilled_count', 'unbilledCount']),
      ),
      paidAmount: AdminJson.number(
        AdminJson.firstValue(nested, const ['paid_amount', 'paidAmount']),
      ),
      pendingAmount: AdminJson.number(
        AdminJson.firstValue(nested, const ['pending_amount', 'pendingAmount']),
      ),
      unbilledAmount: AdminJson.number(
        AdminJson.firstValue(nested, const [
          'unbilled_amount',
          'unbilledAmount',
        ]),
      ),
      discountTotal: AdminJson.number(
        AdminJson.firstValue(nested, const ['discount_total', 'discountTotal']),
      ),
    );
  }
}

class AdminMonthlyFeePage {
  final List<AdminMonthlyFee> items;
  final int page;
  final int? total;
  final int? lastPage;
  final bool hasMore;

  /// Due amount reported by the unpaid endpoint for every page.
  final num? totalDue;

  /// Paid amount for the current monthly-fee filters, covering every page.
  final num? totalPaid;

  /// Fee amount for the current monthly-fee filters, covering every page.
  final num? totalAmount;

  /// Current-month summary. Independent of the list filters.
  final AdminMonthlyFeeMonthSummary? monthSummary;

  const AdminMonthlyFeePage({
    this.items = const [],
    this.page = 1,
    this.total,
    this.lastPage,
    this.hasMore = false,
    this.totalDue,
    this.totalPaid,
    this.totalAmount,
    this.monthSummary,
  });

  factory AdminMonthlyFeePage.fromPayload(dynamic payload, {int page = 1}) {
    final root = payload is Map ? AdminJson.map(payload) : <String, dynamic>{};
    final items = AdminMonthlyFee.listFromPayload(payload);
    final meta = _findMeta(root);
    final currentPage =
        AdminJson.integer(
          AdminJson.firstValue(meta, const ['current_page', 'page']),
        ) ??
        AdminJson.integer(
          AdminJson.firstValue(root, const ['current_page', 'page']),
        ) ??
        page;
    final lastPage =
        AdminJson.integer(
          AdminJson.firstValue(meta, const [
            'last_page',
            'lastPage',
            'total_pages',
          ]),
        ) ??
        AdminJson.integer(
          AdminJson.firstValue(root, const ['last_page', 'total_pages']),
        );
    final total =
        AdminJson.integer(
          AdminJson.firstValue(meta, const ['total', 'count']),
        ) ??
        AdminJson.integer(
          AdminJson.firstValue(root, const ['total', 'total_count', 'count']),
        );
    final nextPageUrl = AdminJson.firstString(meta, const [
      'next_page_url',
      'nextPageUrl',
    ]);
    final explicitHasMore = AdminJson.firstValue(meta, const ['has_more']);
    var hasMore = false;
    if (explicitHasMore != null) {
      hasMore = AdminJson.boolean(explicitHasMore);
    } else if (lastPage != null) {
      hasMore = currentPage < lastPage;
    } else if (nextPageUrl != null) {
      hasMore = true;
    }
    final data = root['data'] is Map
        ? AdminJson.map(root['data'])
        : const <String, dynamic>{};
    final totalDue = AdminJson.number(
      AdminJson.firstValue(root, const ['totalDue', 'total_due']) ??
          AdminJson.firstValue(data, const ['totalDue', 'total_due']),
    );
    final totalPaid = AdminJson.number(
      AdminJson.firstValue(root, const ['totalPaid', 'total_paid']) ??
          AdminJson.firstValue(data, const ['totalPaid', 'total_paid']),
    );
    final totalAmount = AdminJson.number(
      AdminJson.firstValue(root, const ['totalAmount', 'total_amount']) ??
          AdminJson.firstValue(data, const ['totalAmount', 'total_amount']),
    );
    final monthSummary = AdminMonthlyFeeMonthSummary.fromPayload(payload);

    return AdminMonthlyFeePage(
      items: items,
      page: currentPage,
      total: total,
      lastPage: lastPage,
      hasMore: hasMore,
      totalDue: totalDue,
      totalPaid: totalPaid,
      totalAmount: totalAmount,
      monthSummary: monthSummary.hasValue ? monthSummary : null,
    );
  }

  static Map<String, dynamic> _findMeta(Map<String, dynamic> root) {
    for (final key in const ['meta', 'pagination', 'page_info']) {
      final value = root[key];
      if (value is Map) return AdminJson.map(value);
    }
    final data = root['data'];
    if (data is Map) {
      final map = AdminJson.map(data);
      for (final key in const ['meta', 'pagination']) {
        final value = map[key];
        if (value is Map) return AdminJson.map(value);
      }
      for (final key in const ['monthlyFees', 'monthly_fees', 'students']) {
        final value = map[key];
        if (value is Map) return AdminJson.map(value);
      }
      return map;
    }
    // The API helper unwraps `data`, so the paginated list can sit directly
    // under keys such as `students` on the unpaid dues response.
    for (final key in const [
      'monthlyFees',
      'monthly_fees',
      'students',
      'unpaid_fees',
      'dues',
    ]) {
      final value = root[key];
      if (value is Map) return AdminJson.map(value);
    }
    return const {};
  }
}

class AdminMonthlyFeeOptions {
  final List<AdminOption> classes;
  final List<AdminOption> students;
  final Map<String, dynamic> currentValues;
  final Map<String, dynamic> raw;

  const AdminMonthlyFeeOptions({
    this.classes = const [],
    this.students = const [],
    this.currentValues = const {},
    this.raw = const {},
  });

  factory AdminMonthlyFeeOptions.fromJson(dynamic value) {
    final root = AdminJson.map(value);
    final data = root['data'] is Map ? AdminJson.map(root['data']) : root;
    final merged = <String, dynamic>{...data, ...root};

    List<AdminOption> optionsFor(List<String> keys) {
      for (final key in keys) {
        final options = AdminOption.listFrom(merged[key]);
        if (options.isNotEmpty) return options;
      }
      return const [];
    }

    final current = <String, dynamic>{};
    final currentRaw = merged['current'] ?? merged['values'];
    if (currentRaw is Map) current.addAll(AdminJson.map(currentRaw));
    final nested =
        merged['monthly_fee'] ?? merged['monthlyFee'] ?? merged['record'];
    if (nested is Map) {
      final map = AdminJson.map(nested);
      for (final entry in map.entries) {
        current.putIfAbsent(entry.key, () => entry.value);
      }
    }
    for (final key in const [
      'id',
      'student_id',
      'month',
      'payment_year',
      'amount',
      'discount',
      'status',
      'paid_date',
      'notes',
    ]) {
      if (merged.containsKey(key) && merged[key] != null) {
        current.putIfAbsent(key, () => merged[key]);
      }
    }

    return AdminMonthlyFeeOptions(
      classes: optionsFor(const [
        'classes',
        'class_list',
        'class_batches',
        'batches',
      ]),
      students: optionsFor(const [
        'students',
        'student_list',
        'existing_students',
      ]),
      currentValues: current,
      raw: merged,
    );
  }
}

class AdminFeeCollectionOptions {
  final List<AdminOption> classes;
  final List<AdminOption> feeTypes;
  final List<AdminOption> students;
  final Map<String, dynamic> currentValues;
  final List<AdminFeeLine> currentFees;
  final Map<String, dynamic> raw;

  const AdminFeeCollectionOptions({
    this.classes = const [],
    this.feeTypes = const [],
    this.students = const [],
    this.currentValues = const {},
    this.currentFees = const [],
    this.raw = const {},
  });

  factory AdminFeeCollectionOptions.fromJson(dynamic value) {
    final root = AdminJson.map(value);
    final data = root['data'] is Map ? AdminJson.map(root['data']) : root;
    final merged = <String, dynamic>{...data, ...root};

    List<AdminOption> optionsFor(List<String> keys) {
      for (final key in keys) {
        final options = AdminOption.listFrom(merged[key]);
        if (options.isNotEmpty) return options;
      }
      return const [];
    }

    final current = <String, dynamic>{};
    final currentRaw = merged['current'] ?? merged['values'];
    if (currentRaw is Map) current.addAll(AdminJson.map(currentRaw));
    final prefill = merged['prefill'];
    if (prefill is Map) current.addAll(AdminJson.map(prefill));
    final nested = merged['finance'] ?? merged['record'];
    Map<String, dynamic> nestedMap = const {};
    if (nested is Map) {
      nestedMap = AdminJson.map(nested);
      for (final entry in nestedMap.entries) {
        current.putIfAbsent(entry.key, () => entry.value);
      }
    }
    for (final key in const [
      'id',
      'student_id',
      'studentId',
      'class_id',
      'classId',
      'date',
      'notes',
      'fee_type_id',
      'feeTypeId',
      'fee_type_name',
      'feeTypeName',
      'fee_type',
      'feeType',
      'amount',
      'fee_amount',
      'feeAmount',
    ]) {
      if (merged.containsKey(key) && merged[key] != null) {
        current.putIfAbsent(key, () => merged[key]);
      }
    }

    final lines = <AdminFeeLine>[];
    final rawFees =
        current['fees'] ??
        current['fee_items'] ??
        current['feeItems'] ??
        current['fee_lines'] ??
        current['feeLines'] ??
        current['items'] ??
        nestedMap['fees'] ??
        nestedMap['fee_items'] ??
        nestedMap['feeItems'] ??
        nestedMap['fee_lines'] ??
        nestedMap['feeLines'] ??
        nestedMap['items'] ??
        merged['fees'] ??
        merged['fee_items'] ??
        merged['feeItems'] ??
        merged['fee_lines'] ??
        merged['feeLines'] ??
        merged['items'];
    if (rawFees is List) {
      for (final item in rawFees) {
        if (item is Map) lines.add(AdminFeeLine.fromJson(item));
      }
    }
    if (lines.isEmpty &&
        (current.containsKey('fee_type_id') ||
            current.containsKey('feeTypeId') ||
            current['fee_type'] is Map ||
            current['feeType'] is Map ||
            current.containsKey('fee_type') ||
            current.containsKey('feeType') ||
            current.containsKey('fee_type_name') ||
            current.containsKey('feeTypeName'))) {
      lines.add(AdminFeeLine.fromJson(current));
    }

    return AdminFeeCollectionOptions(
      classes: optionsFor(const [
        'classes',
        'class_list',
        'class_batches',
        'batches',
      ]),
      feeTypes: optionsFor(const [
        'feeTypes',
        'fee_types',
        'feetypes',
        'fee_categories',
      ]),
      students: optionsFor(const [
        'students',
        'student_list',
        'existing_students',
      ]),
      currentValues: current,
      currentFees: lines,
      raw: merged,
    );
  }
}

class AdminOtherFeeReceipt {
  final String id;
  final String? studentId;
  final String? studentName;
  final String? classId;
  final String? className;
  final String? date;
  final List<AdminFeeLine> feeLines;
  final int itemCount;
  final num totalAmount;
  final String? notes;
  final List<String> recordIds;
  final Map<String, dynamic> raw;

  const AdminOtherFeeReceipt({
    required this.id,
    this.studentId,
    this.studentName,
    this.classId,
    this.className,
    this.date,
    this.feeLines = const [],
    this.itemCount = 0,
    this.totalAmount = 0,
    this.notes,
    this.recordIds = const [],
    this.raw = const {},
  });

  int get feeItemCount => feeLines.isNotEmpty ? feeLines.length : itemCount;

  String get groupKey {
    final student = (studentId ?? studentName ?? '').trim();
    final day = (date ?? '').trim();
    if (student.isEmpty || day.isEmpty) return 'id:$id';
    final parsed = DateTime.tryParse(day);
    final normalizedDay = parsed == null
        ? day
        : '${parsed.year}-${parsed.month.toString().padLeft(2, '0')}-${parsed.day.toString().padLeft(2, '0')}';
    return '$student|$normalizedDay';
  }

  static List<AdminOtherFeeReceipt> groupByStudentAndDate(
    List<AdminOtherFeeReceipt> records,
  ) {
    final groups = <String, List<AdminOtherFeeReceipt>>{};
    for (final record in records) {
      groups.putIfAbsent(record.groupKey, () => []).add(record);
    }
    return [
      for (final group in groups.values)
        if (group.length == 1 && group.first.recordIds.isNotEmpty)
          group.first
        else
          AdminOtherFeeReceipt(
            id: group.first.id,
            studentId: group.first.studentId,
            studentName: group.first.studentName,
            classId: group.first.classId,
            className: group.first.className,
            date: group.first.date,
            feeLines: [for (final record in group) ...record.feeLines],
            itemCount: group.fold<int>(
              0,
              (sum, record) =>
                  sum +
                  (record.feeLines.isNotEmpty
                      ? record.feeLines.length
                      : record.itemCount),
            ),
            totalAmount: group.fold<num>(
              0,
              (sum, record) =>
                  sum +
                  (record.feeLines.isEmpty
                      ? record.totalAmount
                      : record.feeLines.fold<num>(
                          0,
                          (lineSum, line) => lineSum + line.amount,
                        )),
            ),
            notes: group
                .map((record) => record.notes?.trim() ?? '')
                .firstWhere((note) => note.isNotEmpty, orElse: () => ''),
            recordIds: [
              for (final record in group)
                ...(record.recordIds.isEmpty ? [record.id] : record.recordIds),
            ],
            raw: group.first.raw,
          ),
    ];
  }

  factory AdminOtherFeeReceipt.fromJson(dynamic value) {
    var root = AdminJson.map(value);
    final nestedData = root['data'];
    if (nestedData is Map) {
      root = {...AdminJson.map(nestedData), ...root};
    }
    final nestedFinance = _firstNonEmptyMap(
      [root],
      const [
        'finance',
        'income',
        'record',
        'receipt',
        'fee_collection',
        'feeCollection',
      ],
    );
    final primary = nestedFinance.isEmpty ? root : {...root, ...nestedFinance};
    final studentValue = primary['student'];
    final studentRaw = _firstNonEmptyMap(
      [primary],
      const ['student', 'student_info', 'studentInfo'],
    );
    final userRaw = AdminJson.firstMap(studentRaw, const [
      'user',
      'account',
      'parent',
      'guardian',
    ]);
    final classRaw = _firstNonEmptyMap(
      [primary, studentRaw],
      const ['class', 'school_class', 'schoolClass', 'batch'],
    );
    final lines = _extractFeeLines(primary);
    final hasSingleFeeType =
        AdminJson.firstValue(primary, const [
          'fee_type_id',
          'feeTypeId',
          'fee_type',
          'feeType',
          'fee_type_name',
          'feeTypeName',
          'fee_type_label',
          'feeTypeLabel',
        ]) !=
        null;
    final hasSingleFeeAmount =
        AdminJson.firstValue(primary, const [
          'amount',
          'fee_amount',
          'feeAmount',
          'price',
        ]) !=
        null;
    if (lines.isEmpty && hasSingleFeeType && hasSingleFeeAmount) {
      lines.add(AdminFeeLine.fromJson(primary));
    }
    final computedTotal = lines.fold<num>(
      0,
      (total, line) => total + line.amount,
    );
    final studentText =
        AdminJson.string(studentValue) ??
        AdminJson.string(primary['student_name']) ??
        AdminJson.string(primary['studentName']) ??
        '';
    final studentObjectId = studentValue is Map
        ? AdminJson.idOf(studentValue)
        : studentValue is num
        ? studentValue.toString()
        : null;
    final className =
        AdminJson.firstString(primary, const [
          'class_name',
          'className',
          'batch_name',
          'batchName',
        ]) ??
        AdminJson.firstString(studentRaw, const [
          'class_name',
          'className',
          'batch_name',
          'batchName',
        ]) ??
        AdminJson.firstString(classRaw, const ['name', 'title', 'label']) ??
        AdminJson.string(primary['class']) ??
        AdminJson.string(studentRaw['class']) ??
        AdminJson.string(primary['batch']) ??
        AdminJson.string(studentRaw['batch']);
    final classId =
        AdminJson.firstString(primary, const [
          'class_id',
          'classId',
          'batch_id',
          'batchId',
        ]) ??
        AdminJson.firstString(studentRaw, const [
          'class_id',
          'classId',
          'batch_id',
          'batchId',
        ]) ??
        AdminJson.firstString(classRaw, const ['id']) ??
        (primary['class'] is Map ? AdminJson.idOf(primary['class']) : null) ??
        (studentRaw['class'] is Map
            ? AdminJson.idOf(studentRaw['class'])
            : null);
    final totalValue = AdminJson.firstValue(primary, const [
      'total_amount',
      'totalAmount',
      'total',
      'amount',
    ]);
    return AdminOtherFeeReceipt(
      id:
          AdminJson.firstString(primary, const [
            'id',
            'finance_id',
            'financeId',
            'receipt_id',
            'receiptId',
          ]) ??
          '',
      studentId:
          AdminJson.firstString(primary, const ['student_id', 'studentId']) ??
          AdminJson.firstString(studentRaw, const ['id']) ??
          studentObjectId,
      studentName:
          AdminJson.firstString(primary, const [
            'student_name',
            'studentName',
          ]) ??
          AdminJson.firstString(studentRaw, const [
            'name',
            'student_name',
            'studentName',
            'full_name',
            'fullName',
          ]) ??
          AdminJson.firstString(userRaw, const ['name']) ??
          (studentText.trim().isEmpty ? null : studentText.trim()),
      classId: classId,
      className: className,
      date: AdminJson.firstString(primary, const [
        'date',
        'payment_date',
        'paymentDate',
        'collection_date',
        'collectionDate',
        'created_at',
        'createdAt',
      ]),
      feeLines: lines,
      itemCount:
          AdminJson.integer(
            AdminJson.firstValue(primary, const [
              'item_count',
              'itemCount',
              'items_count',
              'itemsCount',
              'fee_count',
              'feeCount',
              'fee_items_count',
              'feeItemsCount',
            ]),
          ) ??
          lines.length,
      totalAmount: AdminJson.number(totalValue) ?? computedTotal,
      notes: AdminJson.firstString(primary, const ['notes', 'note']),
      raw: root.isEmpty ? primary : root,
    );
  }

  AdminOtherFeeReceipt mergeFallback(AdminOtherFeeReceipt? fallback) {
    if (fallback == null) return this;
    String? pick(String? value, String? other) =>
        (value ?? '').trim().isEmpty ? other : value;
    final mergedLines = feeLines.isNotEmpty ? feeLines : fallback.feeLines;
    final resolvedTotal = totalAmount != 0 || feeLines.isNotEmpty
        ? totalAmount
        : fallback.totalAmount;
    final resolvedItemCount = feeLines.isNotEmpty
        ? feeLines.length
        : itemCount > 0
        ? itemCount
        : fallback.itemCount;
    return AdminOtherFeeReceipt(
      id: id.trim().isEmpty ? fallback.id : id,
      studentId: pick(studentId, fallback.studentId),
      studentName: pick(studentName, fallback.studentName),
      classId: pick(classId, fallback.classId),
      className: pick(className, fallback.className),
      date: pick(date, fallback.date),
      feeLines: mergedLines,
      itemCount: resolvedItemCount,
      totalAmount: resolvedTotal,
      notes: pick(notes, fallback.notes),
      recordIds: recordIds.isNotEmpty ? recordIds : fallback.recordIds,
      raw: raw.isNotEmpty ? raw : fallback.raw,
    );
  }

  static List<AdminFeeLine> _extractFeeLines(Map<String, dynamic> source) {
    const keys = [
      'fees',
      'fee_items',
      'feeItems',
      'fee_lines',
      'feeLines',
      'items',
      'fee_details',
      'feeDetails',
      'fee_collections',
      'feeCollections',
      'collection_items',
      'collectionItems',
      'income_items',
      'incomeItems',
      'breakdown',
      'fee_breakdown',
      'feeBreakdown',
      'lines',
      'details',
    ];
    List<AdminFeeLine> parseList(dynamic raw) {
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map(AdminFeeLine.fromJson)
          .toList(growable: false);
    }

    for (final key in keys) {
      final value = source[key];
      final direct = parseList(value);
      if (direct.isNotEmpty) return direct;
      if (value is Map) {
        final map = AdminJson.map(value);
        for (final nestedKey in const [
          'data',
          'fees',
          'fee_items',
          'feeItems',
          'fee_lines',
          'feeLines',
          'items',
          'fee_collections',
          'feeCollections',
          'income_items',
          'incomeItems',
          'lines',
          'details',
        ]) {
          final nested = parseList(map[nestedKey]);
          if (nested.isNotEmpty) return nested;
        }
      }
    }
    return <AdminFeeLine>[];
  }

  static Map<String, dynamic> _firstNonEmptyMap(
    List<Map<String, dynamic>> sources,
    List<String> keys,
  ) {
    for (final source in sources) {
      final map = AdminJson.firstMap(source, keys);
      if (map.isNotEmpty) return map;
    }
    return const {};
  }
}

class AdminFinancePage {
  final List<AdminOtherFeeReceipt> items;
  final int page;
  final int? total;
  final int? lastPage;
  final bool hasMore;

  const AdminFinancePage({
    this.items = const [],
    this.page = 1,
    this.total,
    this.lastPage,
    this.hasMore = false,
  });

  factory AdminFinancePage.fromPayload(dynamic payload, {int page = 1}) {
    final root = payload is Map ? AdminJson.map(payload) : <String, dynamic>{};
    final items = _listFromPayload(payload);
    final meta = _findMeta(root);
    final currentPage =
        AdminJson.integer(
          AdminJson.firstValue(meta, const ['current_page', 'page']),
        ) ??
        AdminJson.integer(
          AdminJson.firstValue(root, const ['current_page', 'page']),
        ) ??
        page;
    final lastPage =
        AdminJson.integer(
          AdminJson.firstValue(meta, const [
            'last_page',
            'lastPage',
            'total_pages',
          ]),
        ) ??
        AdminJson.integer(
          AdminJson.firstValue(root, const ['last_page', 'total_pages']),
        );
    final total =
        AdminJson.integer(
          AdminJson.firstValue(meta, const ['total', 'count']),
        ) ??
        AdminJson.integer(
          AdminJson.firstValue(root, const ['total', 'total_count', 'count']),
        );
    final nextPageUrl = AdminJson.firstString(meta, const [
      'next_page_url',
      'nextPageUrl',
    ]);
    final explicitHasMore = AdminJson.firstValue(meta, const ['has_more']);
    var hasMore = false;
    if (explicitHasMore != null) {
      hasMore = AdminJson.boolean(explicitHasMore);
    } else if (lastPage != null) {
      hasMore = currentPage < lastPage;
    } else if (nextPageUrl != null) {
      hasMore = true;
    }
    return AdminFinancePage(
      items: items,
      page: currentPage,
      total: total,
      lastPage: lastPage,
      hasMore: hasMore,
    );
  }

  static List<AdminOtherFeeReceipt> _listFromPayload(dynamic payload) {
    if (payload is List) {
      return payload
          .whereType<Map>()
          .map(AdminOtherFeeReceipt.fromJson)
          .toList(growable: false);
    }
    if (payload is! Map) return const [];
    final root = AdminJson.map(payload);
    for (final key in const [
      'finances',
      'income',
      'receipts',
      'items',
      'records',
      'results',
      'data',
    ]) {
      final value = root[key];
      if (value is List) {
        return value
            .whereType<Map>()
            .map(AdminOtherFeeReceipt.fromJson)
            .toList(growable: false);
      }
      if (value is Map) {
        final nested = AdminJson.map(value);
        for (final nestedKey in const [
          'data',
          'items',
          'finances',
          'income',
          'receipts',
          'records',
          'results',
        ]) {
          final list = nested[nestedKey];
          if (list is List) {
            return list
                .whereType<Map>()
                .map(AdminOtherFeeReceipt.fromJson)
                .toList(growable: false);
          }
        }
      }
    }
    return const [];
  }

  static Map<String, dynamic> _findMeta(Map<String, dynamic> root) {
    for (final key in const ['meta', 'pagination', 'page_info']) {
      final value = root[key];
      if (value is Map) return AdminJson.map(value);
    }
    final data = root['data'];
    if (data is Map) {
      final map = AdminJson.map(data);
      for (final key in const ['meta', 'pagination']) {
        final value = map[key];
        if (value is Map) return AdminJson.map(value);
      }
      final nested = AdminJson.nestedPagination(map);
      if (nested != null) return nested;
      return map;
    }
    // Income and other fees keep pagination inside `finances`.
    return AdminJson.nestedPagination(root) ?? const {};
  }
}

class AdminFeeType {
  final String id;
  final String name;
  final String? description;
  final bool isActive;
  final Map<String, dynamic> raw;

  const AdminFeeType({
    required this.id,
    required this.name,
    this.description,
    this.isActive = true,
    this.raw = const {},
  });

  factory AdminFeeType.fromJson(dynamic value) {
    final root = AdminJson.map(value);
    final raw = root['fee_type'] is Map
        ? AdminJson.map(root['fee_type'])
        : root;
    return AdminFeeType(
      id:
          AdminJson.firstString(raw, const ['id', 'fee_type_id']) ??
          AdminJson.firstString(root, const ['id']) ??
          '',
      name: AdminJson.firstString(raw, const ['name', 'title', 'label']) ?? '',
      description: AdminJson.firstString(raw, const ['description', 'notes']),
      isActive: !raw.containsKey('is_active') && !raw.containsKey('status')
          ? true
          : raw.containsKey('status')
          ? _normalizeStatus(AdminJson.firstString(raw, const ['status'])) ==
                'active'
          : AdminJson.boolean(raw['is_active']),
      raw: root.isEmpty ? raw : root,
    );
  }

  static List<AdminFeeType> listFromPayload(dynamic payload) {
    final root = payload is Map ? AdminJson.map(payload) : <String, dynamic>{};
    dynamic source = payload;
    if (payload is Map) {
      for (final key in const ['fee_types', 'feeTypes', 'items', 'data']) {
        final value = root[key];
        if (value is List) {
          source = value;
          break;
        }
        if (value is Map) {
          final nested = AdminJson.map(value);
          for (final nestedKey in const ['data', 'items', 'fee_types']) {
            final list = nested[nestedKey];
            if (list is List) {
              source = list;
              break;
            }
          }
        }
      }
    }
    if (source is List) {
      return source
          .whereType<Map>()
          .map(AdminFeeType.fromJson)
          .toList(growable: false);
    }
    return const [];
  }
}

class AdminFeeTypeFormOptions {
  final Map<String, dynamic> currentValues;
  final Map<String, dynamic> raw;

  const AdminFeeTypeFormOptions({
    this.currentValues = const {},
    this.raw = const {},
  });

  factory AdminFeeTypeFormOptions.fromJson(dynamic value) {
    final root = AdminJson.map(value);
    final data = root['data'] is Map ? AdminJson.map(root['data']) : root;
    final merged = <String, dynamic>{...data, ...root};
    final current = <String, dynamic>{};
    final currentRaw = merged['current'] ?? merged['values'];
    if (currentRaw is Map) current.addAll(AdminJson.map(currentRaw));
    final nested = merged['fee_type'] ?? merged['record'];
    if (nested is Map) {
      final map = AdminJson.map(nested);
      for (final entry in map.entries) {
        current.putIfAbsent(entry.key, () => entry.value);
      }
    }
    for (final key in const ['id', 'name', 'description', 'is_active']) {
      if (merged.containsKey(key) && merged[key] != null) {
        current.putIfAbsent(key, () => merged[key]);
      }
    }
    return AdminFeeTypeFormOptions(currentValues: current, raw: merged);
  }
}

class AdminMonthlyFeeAmount {
  final String id;
  final String? classId;
  final String? className;
  final num amount;
  final String status;
  final Map<String, dynamic> raw;

  const AdminMonthlyFeeAmount({
    required this.id,
    this.classId,
    this.className,
    this.amount = 0,
    this.status = 'active',
    this.raw = const {},
  });

  bool get isActive => status == 'active';

  factory AdminMonthlyFeeAmount.fromJson(dynamic value) {
    final root = AdminJson.map(value);
    final raw = root['monthly_fee_amount'] is Map
        ? AdminJson.map(root['monthly_fee_amount'])
        : root;
    final classRaw = AdminJson.firstMap(raw, const [
      'class',
      'school_class',
      'batch',
    ]);
    return AdminMonthlyFeeAmount(
      id:
          AdminJson.firstString(raw, const [
            'id',
            'monthly_fee_amount_id',
            'monthlyFeeAmountId',
          ]) ??
          AdminJson.firstString(root, const ['id']) ??
          '',
      classId:
          AdminJson.firstString(raw, const ['class_id', 'classId']) ??
          AdminJson.firstString(classRaw, const ['id']) ??
          AdminJson.idOf(raw['class']),
      className:
          AdminJson.firstString(raw, const [
            'class_name',
            'className',
            'batch_name',
          ]) ??
          AdminJson.firstString(classRaw, const ['name', 'title', 'label']) ??
          (raw['class'] is String && (raw['class'] as String).trim().isNotEmpty
              ? (raw['class'] as String).trim()
              : null),
      amount:
          AdminJson.number(
            AdminJson.firstValue(raw, const [
              'amount',
              'monthly_fee_amount',
              'fee_amount',
              'monthly_amount',
            ]),
          ) ??
          0,
      status: _normalizeStatus(
        AdminJson.firstString(raw, const ['status', 'state']),
      ),
      raw: root.isEmpty ? raw : root,
    );
  }

  static List<AdminMonthlyFeeAmount> listFromPayload(dynamic payload) {
    final root = payload is Map ? AdminJson.map(payload) : <String, dynamic>{};
    dynamic source = payload;
    if (payload is Map) {
      for (final key in const [
        'monthly_fee_amounts',
        'fee_amounts',
        'feeAmounts',
        'items',
        'data',
      ]) {
        final value = root[key];
        if (value is List) {
          source = value;
          break;
        }
        if (value is Map) {
          final nested = AdminJson.map(value);
          for (final nestedKey in const [
            'data',
            'items',
            'monthly_fee_amounts',
            'feeAmounts',
            'fee_amounts',
          ]) {
            final list = nested[nestedKey];
            if (list is List) {
              source = list;
              break;
            }
          }
        }
      }
    }
    if (source is List) {
      return source
          .whereType<Map>()
          .map(AdminMonthlyFeeAmount.fromJson)
          .toList(growable: false);
    }
    return const [];
  }
}

class AdminMonthlyFeeAmountOptions {
  final List<AdminOption> classes;
  final Map<String, dynamic> currentValues;
  final Map<String, dynamic> raw;

  const AdminMonthlyFeeAmountOptions({
    this.classes = const [],
    this.currentValues = const {},
    this.raw = const {},
  });

  factory AdminMonthlyFeeAmountOptions.fromJson(dynamic value) {
    final root = AdminJson.map(value);
    final data = root['data'] is Map ? AdminJson.map(root['data']) : root;
    final merged = <String, dynamic>{...data, ...root};
    final current = <String, dynamic>{};
    final currentRaw = merged['current'] ?? merged['values'];
    if (currentRaw is Map) current.addAll(AdminJson.map(currentRaw));
    final nested = merged['monthly_fee_amount'] ?? merged['record'];
    if (nested is Map) {
      final map = AdminJson.map(nested);
      for (final entry in map.entries) {
        current.putIfAbsent(entry.key, () => entry.value);
      }
    }
    for (final key in const ['id', 'class_id', 'amount', 'status']) {
      if (merged.containsKey(key) && merged[key] != null) {
        current.putIfAbsent(key, () => merged[key]);
      }
    }
    List<AdminOption> optionsFor(List<String> keys) {
      for (final key in keys) {
        final options = AdminOption.listFrom(merged[key]);
        if (options.isNotEmpty) return options;
      }
      return const [];
    }

    return AdminMonthlyFeeAmountOptions(
      classes: optionsFor(const [
        'classes',
        'class_list',
        'class_batches',
        'batches',
      ]),
      currentValues: current,
      raw: merged,
    );
  }
}

class AdminFeeReportRow {
  final String label;
  final String? studentName;
  final String? month;
  final num? amount;
  final num? paidAmount;
  final num? dueAmount;
  final String? status;
  final Map<String, dynamic> raw;

  const AdminFeeReportRow({
    required this.label,
    this.studentName,
    this.month,
    this.amount,
    this.paidAmount,
    this.dueAmount,
    this.status,
    this.raw = const {},
  });

  String get normalizedStatus => _normalizeStatus(status);
  bool get isPaid => normalizedStatus == 'paid';
  bool get isPending => normalizedStatus == 'pending';

  factory AdminFeeReportRow.fromJson(dynamic value, {String? fallbackStudent}) {
    final root = AdminJson.map(value);
    final month = AdminJson.firstString(root, const [
      'month',
      'month_name',
      'payment_month',
    ]);
    final studentName =
        AdminJson.firstString(root, const [
          'student_name',
          'studentName',
          'father_name',
        ]) ??
        AdminJson.firstString(AdminJson.map(root['student']), const [
          'name',
          'student_name',
        ]) ??
        fallbackStudent;
    final label =
        month ??
        studentName ??
        AdminJson.firstString(root, const ['name', 'title', 'label']) ??
        (root.isEmpty ? '' : AdminJson.humanizeKey(root.keys.first));
    return AdminFeeReportRow(
      label: label,
      studentName: studentName,
      month: month,
      amount: AdminJson.number(
        AdminJson.firstValue(root, const [
          'amount',
          'monthly_fee_amount',
          'fee_amount',
          'total_amount',
          'total',
        ]),
      ),
      paidAmount: AdminJson.number(
        AdminJson.firstValue(root, const [
          'paid_amount',
          'paid',
          'collected_amount',
          'collected',
        ]),
      ),
      dueAmount: AdminJson.number(
        AdminJson.firstValue(root, const [
          'due_amount',
          'unpaid_amount',
          'due',
        ]),
      ),
      status: AdminJson.firstString(root, const ['status', 'payment_status']),
      raw: root,
    );
  }
}

class AdminFeeReport {
  final String? className;
  final String? studentName;
  final int? year;
  final num? totalAmount;
  final num? paidAmount;
  final num? dueAmount;
  final List<AdminFeeReportRow> rows;
  final Map<String, dynamic> raw;

  const AdminFeeReport({
    this.className,
    this.studentName,
    this.year,
    this.totalAmount,
    this.paidAmount,
    this.dueAmount,
    this.rows = const [],
    this.raw = const {},
  });

  factory AdminFeeReport.fromJson(dynamic value) {
    final root = AdminJson.map(value);
    final data = root['data'] is Map ? AdminJson.map(root['data']) : root;
    final merged = <String, dynamic>{...data, ...root};
    final summaryMap = merged['summary'] is Map
        ? AdminJson.map(merged['summary'])
        : const <String, dynamic>{};
    final reportMap = merged['report'] is Map
        ? AdminJson.map(merged['report'])
        : const <String, dynamic>{};
    final sources = [merged, reportMap, summaryMap];

    num? pickNum(List<String> keys) {
      for (final source in sources) {
        final value = AdminJson.number(AdminJson.firstValue(source, keys));
        if (value != null) return value;
      }
      return null;
    }

    String? pickString(List<String> keys) {
      for (final source in sources) {
        final value = AdminJson.firstString(source, keys);
        if (value != null) return value;
      }
      return null;
    }

    final rows = <AdminFeeReportRow>[];
    dynamic rawRows;
    for (final source in [merged, reportMap]) {
      for (final key in const [
        'monthly_fees',
        'months',
        'rows',
        'fees',
        'records',
        'items',
        'students',
        'data',
      ]) {
        final value = source[key];
        if (value is List && value.isNotEmpty) {
          rawRows = value;
          break;
        }
      }
      if (rawRows != null) break;
    }
    if (rawRows is List) {
      for (final item in rawRows) {
        if (item is! Map) continue;
        final map = AdminJson.map(item);
        final nested = map['monthly_fees'] ?? map['fees'] ?? map['months'];
        if (nested is List && nested.isNotEmpty) {
          final name =
              AdminJson.firstString(map, const ['name', 'student_name']) ??
              AdminJson.firstString(AdminJson.map(map['student']), const [
                'name',
              ]);
          for (final entry in nested) {
            if (entry is Map) {
              rows.add(
                AdminFeeReportRow.fromJson(entry, fallbackStudent: name),
              );
            }
          }
        } else {
          rows.add(AdminFeeReportRow.fromJson(map));
        }
      }
    }

    return AdminFeeReport(
      className: pickString(const ['class_name', 'className', 'batch_name']),
      studentName: pickString(const ['student_name', 'studentName', 'name']),
      year: AdminJson.integer(pickString(const ['year', 'payment_year'])),
      totalAmount: pickNum(const ['total_amount', 'total', 'amount']),
      paidAmount: pickNum(const [
        'paid_amount',
        'total_paid',
        'collected_amount',
      ]),
      dueAmount: pickNum(const ['due_amount', 'total_due', 'unpaid_amount']),
      rows: rows,
      raw: merged,
    );
  }
}

/// One collected monthly, admission, or other-fee row.
class AdminCollectedFee {
  final String id;
  final String source;
  final String? studentId;
  final String? studentName;
  final String? className;
  final String? date;
  final num amount;
  final String? month;
  final int? year;

  const AdminCollectedFee({
    required this.id,
    required this.source,
    this.studentId,
    this.studentName,
    this.className,
    this.date,
    this.amount = 0,
    this.month,
    this.year,
  });

  /// Stable key because monthly, admission, and other rows can share an id.
  String get rowKey => '$source|$id';

  factory AdminCollectedFee.fromJson(dynamic value) {
    final root = AdminJson.map(value);
    final student = root['student'] is Map
        ? AdminJson.map(root['student'])
        : const <String, dynamic>{};
    final source =
        (AdminJson.firstString(root, const ['source', 'type']) ?? 'other')
            .toLowerCase();
    return AdminCollectedFee(
      id: AdminJson.firstString(root, const ['id', 'receipt_id']) ?? '',
      source: source,
      studentId:
          AdminJson.firstString(root, const ['student_id', 'studentId']) ??
          AdminJson.firstString(student, const ['id']),
      studentName:
          AdminJson.firstString(root, const [
            'student_name',
            'studentName',
            'student',
            'name',
          ]) ??
          AdminJson.firstString(student, const ['name']),
      className: AdminJson.firstString(root, const [
        'class',
        'class_name',
        'className',
      ]),
      date: AdminJson.firstString(root, const [
        'date',
        'paid_date',
        'collected_at',
      ]),
      amount:
          AdminJson.number(
            AdminJson.firstValue(root, const [
              'amount',
              'total_amount',
              'totalAmount',
            ]),
          ) ??
          0,
      month: AdminJson.firstString(root, const ['month']),
      year: AdminJson.integer(
        AdminJson.firstValue(root, const ['year', 'payment_year']),
      ),
    );
  }
}

/// Paginated collected-fee list with server totals for the current filters.
class AdminCollectedFeePage {
  final List<AdminCollectedFee> items;
  final int page;
  final int? lastPage;
  final bool hasMore;
  final num? monthlyFeeCollected;
  final num? admissionFees;
  final num? otherFees;
  final num? totalCollected;
  final int? totalCount;

  const AdminCollectedFeePage({
    this.items = const [],
    this.page = 1,
    this.lastPage,
    this.hasMore = false,
    this.monthlyFeeCollected,
    this.admissionFees,
    this.otherFees,
    this.totalCollected,
    this.totalCount,
  });

  factory AdminCollectedFeePage.fromPayload(dynamic payload, {int page = 1}) {
    final root = payload is Map ? AdminJson.map(payload) : <String, dynamic>{};
    final data = root['data'] is Map ? AdminJson.map(root['data']) : root;
    final items = _collectedItems(payload);
    final collection = data['items'] is Map
        ? AdminJson.map(data['items'])
        : data['collected'] is Map
        ? AdminJson.map(data['collected'])
        : data;
    final pagination = data['pagination'] is Map
        ? AdminJson.map(data['pagination'])
        : root['pagination'] is Map
        ? AdminJson.map(root['pagination'])
        : collection;
    final currentPage =
        AdminJson.integer(
          AdminJson.firstValue(pagination, const ['current_page', 'page']),
        ) ??
        AdminJson.integer(
          AdminJson.firstValue(collection, const ['current_page', 'page']),
        ) ??
        page;
    final lastPage =
        AdminJson.integer(
          AdminJson.firstValue(pagination, const [
            'last_page',
            'lastPage',
            'total_pages',
            'totalPages',
          ]),
        ) ??
        AdminJson.integer(
          AdminJson.firstValue(collection, const [
            'last_page',
            'lastPage',
            'total_pages',
            'totalPages',
          ]),
        );
    final totalCount = AdminJson.integer(
      AdminJson.firstValue(root, const ['totalCount', 'total_count']) ??
          AdminJson.firstValue(data, const ['totalCount', 'total_count']) ??
          AdminJson.firstValue(pagination, const ['total', 'totalCount']),
    );
    num? pick(List<String> keys) =>
        AdminJson.number(AdminJson.firstValue(root, keys)) ??
        AdminJson.number(AdminJson.firstValue(data, keys));
    final nextPage =
        AdminJson.firstString(pagination, const [
          'next_page_url',
          'nextPageUrl',
        ]) ??
        AdminJson.firstString(collection, const ['next_page_url']);
    return AdminCollectedFeePage(
      items: items,
      page: currentPage,
      lastPage: lastPage,
      hasMore:
          (lastPage != null && currentPage < lastPage) ||
          nextPage != null ||
          (totalCount != null && items.length < totalCount),
      monthlyFeeCollected: pick(const [
        'monthlyFeeCollected',
        'monthly_fee_collected',
      ]),
      admissionFees: pick(const ['admissionFees', 'admission_fees']),
      otherFees: pick(const ['otherFees', 'other_fees']),
      totalCollected: pick(const ['totalCollected', 'total_collected']),
      totalCount: totalCount,
    );
  }

  static List<AdminCollectedFee> _collectedItems(dynamic payload) {
    if (payload is List) {
      return payload
          .whereType<Map>()
          .map(AdminCollectedFee.fromJson)
          .toList(growable: false);
    }
    if (payload is! Map) return const [];
    final root = AdminJson.map(payload);
    for (final key in const [
      'items',
      'collected',
      'fees',
      'records',
      'results',
      'data',
    ]) {
      final value = root[key];
      if (value is List) {
        return value
            .whereType<Map>()
            .map(AdminCollectedFee.fromJson)
            .toList(growable: false);
      }
      if (value is Map) {
        final nested = AdminJson.map(value);
        final rows = nested['data'] ?? nested['items'];
        if (rows is List) {
          return rows
              .whereType<Map>()
              .map(AdminCollectedFee.fromJson)
              .toList(growable: false);
        }
      }
    }
    return const [];
  }
}
