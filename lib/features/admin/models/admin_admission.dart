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

  factory AdminAdmissionFeeLine.fromJson(dynamic value) {
    final root = AdminJson.map(value);
    final feeType = root['fee_type'] is Map
        ? AdminJson.map(root['fee_type'])
        : const <String, dynamic>{};
    return AdminAdmissionFeeLine(
      feeTypeId:
          AdminJson.firstString(root, const [
            'fee_type_id',
            'feeTypeId',
            'fee_type',
          ]) ??
          AdminJson.firstString(feeType, const ['id']),
      feeTypeName:
          AdminJson.firstString(root, const [
            'fee_type_name',
            'fee_type',
            'name',
            'title',
          ]) ??
          AdminJson.firstString(feeType, const ['name', 'title']),
      amount:
          AdminJson.number(
            AdminJson.firstValue(root, const ['amount', 'fee_amount', 'price']),
          ) ??
          0,
    );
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

    final rawFeeItems =
        rawAdmission['fee_items'] ??
        rawAdmission['fees'] ??
        root['fee_items'] ??
        root['fees'];
    final feeItems = <AdminAdmissionFeeLine>[];
    if (rawFeeItems is List) {
      for (final item in rawFeeItems) {
        if (item is Map) feeItems.add(AdminAdmissionFeeLine.fromJson(item));
      }
    }

    final computedTotal = feeItems.fold<num>(
      0,
      (total, item) => total + item.amount,
    );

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
      totalAmount:
          AdminJson.number(
            AdminJson.firstValue(rawAdmission, const [
              'total_amount',
              'total',
              'amount',
            ]),
          ) ??
          computedTotal,
      raw: root.isEmpty ? rawAdmission : root,
    );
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
      return map;
    }
    return const {};
  }
}
