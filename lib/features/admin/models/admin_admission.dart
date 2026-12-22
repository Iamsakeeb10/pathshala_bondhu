import 'dart:convert';

import 'admin_json.dart';

class AdminAdmissionFeeLine {
  final String? feeTypeId;
  final String? feeTypeName;
  final num amount;

  const AdminAdmissionFeeLine({
    this.feeTypeId,
    this.feeTypeName,
    this.amount = 0,
  });

  static const _amountKeys = [
    'amount',
    'fee_amount',
    'paid_amount',
    'price',
    'cost',
    'total_amount',
    'total',
  ];

  factory AdminAdmissionFeeLine.fromJson(dynamic value) {
    final root = AdminJson.map(value);
    final feeType = root['fee_type'] is Map
        ? AdminJson.map(root['fee_type'])
        : root['feeType'] is Map
        ? AdminJson.map(root['feeType'])
        : const <String, dynamic>{};
    final pivot = root['pivot'] is Map
        ? AdminJson.map(root['pivot'])
        : const <String, dynamic>{};

    // A many-to-many fee type stores the charged amount on its pivot row.
    final amount =
        _firstNonZeroNumber([root, pivot], _amountKeys) ??
        AdminJson.number(AdminJson.firstValue(root, _amountKeys)) ??
        AdminJson.number(AdminJson.firstValue(pivot, _amountKeys)) ??
        0;

    return AdminAdmissionFeeLine(
      feeTypeId:
          AdminJson.firstString(root, const [
            'fee_type_id',
            'feeTypeId',
            'fee_type',
          ]) ??
          AdminJson.firstString(pivot, const ['fee_type_id']) ??
          AdminJson.firstString(feeType, const ['id']) ??
          (root.containsKey('pivot')
              ? AdminJson.firstString(root, const ['id'])
              : null),
      feeTypeName:
          AdminJson.firstString(root, const [
            'fee_type_name',
            'fee_type',
            'name',
            'title',
          ]) ??
          AdminJson.firstString(feeType, const ['name', 'title']),
      amount: amount,
    );
  }

  static num? _firstNonZeroNumber(
    List<Map<String, dynamic>> sources,
    List<String> keys,
  ) {
    for (final source in sources) {
      for (final key in keys) {
        final parsed = AdminJson.number(source[key]);
        if (parsed != null && parsed != 0) return parsed;
      }
    }
    return null;
  }
}

class AdminAdmission {
  final String id;
  final String? studentId;
  final String? studentName;
  final String? className;
  final String? rollNo;
  final String? sessionName;
  final String? admissionDate;
  final String? notes;
  final List<AdminAdmissionFeeLine> feeItems;
  final num totalAmount;
  final Map<String, dynamic> raw;

  const AdminAdmission({
    required this.id,
    this.studentId,
    this.studentName,
    this.className,
    this.rollNo,
    this.sessionName,
    this.admissionDate,
    this.notes,
    this.feeItems = const [],
    this.totalAmount = 0,
    this.raw = const {},
  });

  factory AdminAdmission.fromJson(dynamic value) {
    final root = AdminJson.map(value);
    final rawAdmission = root['admission'] is Map
        ? AdminJson.map(root['admission'])
        : root;
    final studentRaw = _firstNonEmptyMap(
      [rawAdmission, root],
      const ['student'],
    );
    final classRaw = _firstNonEmptyMap(
      [studentRaw, rawAdmission, root],
      const ['class', 'school_class', 'batch'],
    );

    final feeItems = _readFeeItems([rawAdmission, root]);

    final computedTotal = feeItems.fold<num>(
      0,
      (total, item) => total + item.amount,
    );
    final reportedTotal = _readReportedTotal([rawAdmission, root]);

    return AdminAdmission(
      id:
          AdminJson.firstString(rawAdmission, const ['id', 'admission_id']) ??
          AdminJson.firstString(root, const ['id', 'admission_id']) ??
          '',
      studentId:
          AdminJson.firstString(rawAdmission, const [
            'student_id',
            'studentId',
          ]) ??
          AdminJson.firstString(studentRaw, const ['id']),
      studentName:
          AdminJson.firstString(rawAdmission, const [
            'student_name',
            'studentName',
          ]) ??
          AdminJson.firstString(studentRaw, const [
            'name',
            'student_name',
            'full_name',
          ]) ??
          AdminJson.firstString(AdminJson.map(studentRaw['user']), const [
            'name',
          ]),
      className:
          AdminJson.firstString(rawAdmission, const [
            'class_name',
            'className',
            'batch_name',
          ]) ??
          AdminJson.firstString(studentRaw, const [
            'class_name',
            'className',
          ]) ??
          AdminJson.firstString(classRaw, const ['name', 'title', 'label']),
      rollNo:
          AdminJson.firstString(rawAdmission, const [
            'roll_no',
            'rollNo',
            'roll',
          ]) ??
          AdminJson.firstString(studentRaw, const ['roll_no', 'rollNo']),
      sessionName:
          AdminJson.firstString(rawAdmission, const [
            'session_name',
            'session_title',
          ]) ??
          AdminJson.firstString(studentRaw, const [
            'session_name',
            'session_title',
          ]),
      admissionDate: AdminJson.firstString(rawAdmission, const [
        'admission_date',
        'admissionDate',
        'date',
      ]),
      notes: AdminJson.firstString(rawAdmission, const ['notes', 'note']),
      feeItems: feeItems,
      // A reported total of 0 is ignored when the fee lines add up to more,
      // so the list and receipt show the amount that was actually charged.
      totalAmount: reportedTotal != null && reportedTotal != 0
          ? reportedTotal
          : computedTotal != 0
          ? computedTotal
          : reportedTotal ?? 0,
      raw: root.isEmpty ? rawAdmission : root,
    );
  }

  /// Keys that can hold the admission fee lines in list and detail responses.
  static const _feeItemKeys = [
    'fee_items',
    'feeItems',
    'fees',
    'admission_fee_items',
    'admissionFeeItems',
    'admission_fees',
    'admissionFees',
    'admission_items',
    'items',
    'details',
    'fee_types',
    'feeTypes',
    'finances',
  ];

  static const _totalKeys = [
    'total_amount',
    'totalAmount',
    'total',
    'total_fees',
    'total_fee',
    'fee_total',
    'total_cost',
    'cost',
    'paid_amount',
    'amount',
    'fee_amount',
    'fee_items_sum_amount',
    'fees_sum_amount',
    'items_sum_amount',
    'admission_fee_items_sum_amount',
    'admission_fees_sum_amount',
    'fee_items_sum_fee_amount',
  ];

  /// Reads fee lines from the first source that contains a non-empty set.
  static List<AdminAdmissionFeeLine> _readFeeItems(
    List<Map<String, dynamic>> sources,
  ) {
    for (final source in sources) {
      for (final key in _feeItemKeys) {
        var lines = _feeLinesFrom(source[key]);
        if (key == 'fee_types' || key == 'feeTypes') {
          // Fee type options are only charged lines when they carry a pivot.
          lines = _feeLinesFrom(
            source[key] is List
                ? [
                    for (final item in source[key] as List)
                      if (item is Map && item['pivot'] is Map) item,
                  ]
                : null,
          );
        }
        if (lines.isNotEmpty) return lines;
      }
    }
    return const [];
  }

  static List<AdminAdmissionFeeLine> _feeLinesFrom(dynamic raw) {
    var value = raw;
    if (value is String && value.trim().isNotEmpty) {
      try {
        value = jsonDecode(value);
      } catch (_) {
        return const [];
      }
    }
    if (value is Map) {
      final map = AdminJson.map(value);
      // Paginated relation: {"data": [...]}.
      if (map['data'] is List) {
        return _feeLinesFrom(map['data']);
      }
      final lines = <AdminAdmissionFeeLine>[];
      for (final entry in map.entries) {
        final item = entry.value;
        if (item is Map) {
          final line = AdminJson.map(item);
          lines.add(
            AdminAdmissionFeeLine.fromJson({
              if (!line.containsKey('fee_type_id')) 'fee_type_id': entry.key,
              ...line,
            }),
          );
        } else if (int.tryParse(entry.key) != null) {
          final amount = AdminJson.number(item);
          if (amount == null) continue;
          lines.add(
            AdminAdmissionFeeLine(feeTypeId: entry.key, amount: amount),
          );
        }
      }
      return lines;
    }
    if (value is List) {
      return [
        for (final item in value)
          if (item is Map) AdminAdmissionFeeLine.fromJson(item),
      ];
    }
    return const [];
  }

  /// Returns a non-zero reported total when one exists, otherwise the first
  /// reported total, including zero.
  static num? _readReportedTotal(List<Map<String, dynamic>> sources) {
    num? zero;
    for (final source in sources) {
      for (final key in _totalKeys) {
        final parsed = AdminJson.number(source[key]);
        if (parsed == null) continue;
        if (parsed != 0) return parsed;
        zero ??= parsed;
      }
    }
    return zero;
  }

  static Map<String, dynamic> _firstNonEmptyMap(
    List<Map<String, dynamic>> sources,
    List<String> keys,
  ) {
    for (final source in sources) {
      for (final key in keys) {
        final value = source[key];
        if (value is Map) {
          final map = AdminJson.map(value);
          if (map.isNotEmpty) return map;
        }
      }
    }
    return const {};
  }
}

class AdminAdmissionPage {
  final List<AdminAdmission> items;
  final int page;
  final int? total;
  final int? lastPage;
  final bool hasMore;

  const AdminAdmissionPage({
    this.items = const [],
    this.page = 1,
    this.total,
    this.lastPage,
    this.hasMore = false,
  });

  factory AdminAdmissionPage.fromPayload(dynamic payload, {int page = 1}) {
    final root = payload is Map ? AdminJson.map(payload) : <String, dynamic>{};
    final collection = _findCollection(payload);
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
    final explicitHasMore = AdminJson.firstValue(meta, const ['has_more']);
    final nextPageUrl = AdminJson.firstString(meta, const ['next_page_url']);
    var hasMore = false;
    if (explicitHasMore != null) {
      hasMore = AdminJson.boolean(explicitHasMore);
    } else if (lastPage != null) {
      hasMore = currentPage < lastPage;
    } else if (nextPageUrl != null) {
      hasMore = true;
    }

    return AdminAdmissionPage(
      items: collection.map(AdminAdmission.fromJson).toList(growable: false),
      page: currentPage,
      total: total,
      lastPage: lastPage,
      hasMore: hasMore,
    );
  }

  static List<Map<String, dynamic>> _findCollection(dynamic payload) {
    if (payload is List) return AdminJson.mapList(payload);
    if (payload is! Map) return const [];
    final root = AdminJson.map(payload);
    for (final key in const [
      'admissions',
      'items',
      'records',
      'results',
      'data',
    ]) {
      final value = root[key];
      if (value is List) {
        return value.whereType<Map>().map(AdminJson.map).toList();
      }
      if (value is Map) {
        final nested = AdminJson.map(value);
        for (final nestedKey in const [
          'data',
          'items',
          'admissions',
          'records',
          'results',
        ]) {
          final list = nested[nestedKey];
          if (list is List) {
            return list.whereType<Map>().map(AdminJson.map).toList();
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
    return AdminJson.nestedPagination(root) ?? const {};
  }
}
