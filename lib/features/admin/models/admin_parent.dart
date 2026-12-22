import 'admin_json.dart';

class AdminParentChild {
  final String id;
  final String? publicId;
  final String name;
  final String? className;
  final String? rollNo;

  const AdminParentChild({
    required this.id,
    this.publicId,
    required this.name,
    this.className,
    this.rollNo,
  });

  factory AdminParentChild.fromJson(dynamic value) {
    final root = AdminJson.map(value);
    return AdminParentChild(
      id:
          AdminJson.firstString(root, const ['id', 'student_id']) ??
          AdminJson.idOf(root['student']),
      publicId: AdminJson.firstString(root, const ['student_id']),
      name:
          AdminJson.firstString(root, const [
            'name',
            'student_name',
            'full_name',
          ]) ??
          '',
      className:
          AdminJson.firstString(root, const [
            'class_name',
            'className',
            'batch_name',
          ]) ??
          AdminJson.firstString(AdminJson.map(root['class']), const [
            'name',
            'title',
          ]),
      rollNo: AdminJson.firstString(root, const ['roll_no', 'rollNo', 'roll']),
    );
  }
}

class AdminParent {
  final String id;
  final String? parentUniqueId;
  final String? fatherName;
  final String? motherName;
  final String? phone;
  final String? email;
  final String? address;
  final String? fatherJob;
  final String? motherJob;
  final List<AdminParentChild> children;
  final Map<String, dynamic> raw;

  const AdminParent({
    required this.id,
    this.parentUniqueId,
    this.fatherName,
    this.motherName,
    this.phone,
    this.email,
    this.address,
    this.fatherJob,
    this.motherJob,
    this.children = const [],
    this.raw = const {},
  });

  String get displayName {
    final father = fatherName?.trim() ?? '';
    final mother = motherName?.trim() ?? '';
    if (father.isNotEmpty) return father;
    if (mother.isNotEmpty) return mother;
    final parentId = displayId.trim();
    return parentId.isNotEmpty ? parentId : '';
  }

  String get displayId {
    final public = parentUniqueId?.trim() ?? '';
    return public.isNotEmpty ? public : id;
  }

  String get searchableText {
    return [
      displayName,
      id,
      parentUniqueId ?? '',
      phone ?? '',
      fatherName ?? '',
      motherName ?? '',
      email ?? '',
      for (final child in children) ...[child.name, child.className ?? ''],
    ].join(' ').toLowerCase();
  }

  factory AdminParent.fromJson(dynamic value) {
    final root = AdminJson.map(value);
    final rawParent = root['parent'] is Map
        ? AdminJson.map(root['parent'])
        : root;
    final userRaw = AdminJson.firstMap(rawParent, const ['user', 'account']);
    final childrenValue =
        rawParent['children'] ??
        rawParent['students'] ??
        root['children'] ??
        root['students'];
    List<AdminParentChild> children = const [];
    if (childrenValue is List) {
      children = childrenValue
          .whereType<Map>()
          .map(AdminParentChild.fromJson)
          .toList(growable: false);
    } else if (childrenValue is Map) {
      final nested = AdminJson.map(childrenValue);
      final list = nested['data'] ?? nested['students'] ?? nested['items'];
      if (list is List) {
        children = list
            .whereType<Map>()
            .map(AdminParentChild.fromJson)
            .toList(growable: false);
      }
    }

    return AdminParent(
      id:
          AdminJson.firstString(rawParent, const [
            'id',
            'parent_id',
            'parentId',
          ]) ??
          AdminJson.firstString(root, const ['id', 'parent_id']) ??
          '',
      parentUniqueId:
          AdminJson.firstString(rawParent, const ['parent_unique_id']) ??
          AdminJson.firstString(root, const ['parent_unique_id']) ??
          AdminJson.firstString(userRaw, const ['parent_unique_id']),
      fatherName:
          AdminJson.firstString(rawParent, const [
            'father_name',
            'fatherName',
          ]) ??
          AdminJson.firstString(userRaw, const ['name']),
      motherName: AdminJson.firstString(rawParent, const [
        'mother_name',
        'motherName',
      ]),
      phone:
          AdminJson.firstString(rawParent, const [
            'parent_phone',
            'phone',
            'phone_number',
            'mobile',
          ]) ??
          AdminJson.firstString(userRaw, const ['phone', 'phone_number']),
      email:
          AdminJson.firstString(rawParent, const ['email']) ??
          AdminJson.firstString(userRaw, const ['email']),
      address: AdminJson.firstString(rawParent, const ['address']),
      fatherJob: AdminJson.firstString(rawParent, const [
        'father_job',
        'fatherJob',
      ]),
      motherJob: AdminJson.firstString(rawParent, const [
        'mother_job',
        'motherJob',
      ]),
      children: children,
      raw: root.isEmpty ? rawParent : root,
    );
  }
}

class AdminParentPage {
  final List<AdminParent> items;
  final int page;
  final int? total;
  final int? lastPage;
  final bool hasMore;

  const AdminParentPage({
    this.items = const [],
    this.page = 1,
    this.total,
    this.lastPage,
    this.hasMore = false,
  });

  factory AdminParentPage.fromPayload(dynamic payload, {int page = 1}) {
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
    final nextPageUrl = AdminJson.firstString(meta, const [
      'next_page_url',
      'nextPageUrl',
    ]);
    var hasMore = false;
    if (explicitHasMore != null) {
      hasMore = AdminJson.boolean(explicitHasMore);
    } else if (lastPage != null) {
      hasMore = currentPage < lastPage;
    } else if (nextPageUrl != null) {
      hasMore = true;
    }

    return AdminParentPage(
      items: collection.map(AdminParent.fromJson).toList(growable: false),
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
      'parents',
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
          'parents',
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
