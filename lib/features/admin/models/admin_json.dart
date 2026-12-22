class AdminJson {
  AdminJson._();

  static Map<String, dynamic> map(dynamic value) {
    if (value is Map) {
      return value.map((key, item) => MapEntry(key.toString(), item));
    }
    return const {};
  }

  static List<Map<String, dynamic>> mapList(dynamic value) {
    if (value is List) {
      return value.whereType<Map>().map(map).toList(growable: false);
    }
    if (value is Map) {
      for (final entry in value.entries) {
        final nested = entry.value;
        if (nested is List) {
          return nested.whereType<Map>().map(map).toList(growable: false);
        }
      }
    }
    return const [];
  }

  static String? string(dynamic value) {
    if (value == null) return null;
    if (value is Map) return null;
    if (value is List) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static String stringOrEmpty(dynamic value) => string(value) ?? '';

  static num? number(dynamic value) {
    if (value is num) return value;
    if (value is String) {
      final cleaned = value.trim().replaceAll(',', '');
      if (cleaned.isEmpty) return null;
      return num.tryParse(cleaned.replaceAll(RegExp(r'[^0-9.\-]'), ''));
    }
    return null;
  }

  static int? integer(dynamic value) {
    final parsed = number(value);
    if (parsed == null) return null;
    return parsed.toInt();
  }

  static bool boolean(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      return normalized == 'true' || normalized == '1' || normalized == 'yes';
    }
    return false;
  }

  static dynamic firstValue(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      if (!json.containsKey(key)) continue;
      final value = json[key];
      if (value == null) continue;
      if (value is String && value.trim().isEmpty) continue;
      return value;
    }
    return null;
  }

  static String? firstString(Map<String, dynamic> json, List<String> keys) {
    return string(firstValue(json, keys));
  }

  static Map<String, dynamic> firstMap(
    Map<String, dynamic> json,
    List<String> keys,
  ) {
    final value = firstValue(json, keys);
    if (value is Map) return map(value);
    return const {};
  }

  /// Finds Laravel pagination fields stored under a named list, such as
  /// `{students: {current_page: 1, data: [...], last_page: 2}}`.
  ///
  /// The API helper unwraps the outer `data`, so that named object can sit
  /// directly on the payload returned to a parser.
  static Map<String, dynamic>? nestedPagination(Map<String, dynamic> root) {
    bool isPaginator(Map<String, dynamic> value) {
      return value.containsKey('current_page') ||
          value.containsKey('last_page') ||
          value.containsKey('next_page_url');
    }

    Map<String, dynamic>? search(Map<String, dynamic> source, int depth) {
      for (final key in const ['meta', 'pagination', 'page_info']) {
        final value = source[key];
        if (value is Map) return map(value);
      }
      if (isPaginator(source)) return source;
      if (depth >= 2) return null;
      for (final entry in source.entries) {
        if (entry.value is! Map) continue;
        final nested = map(entry.value);
        if (entry.key == 'links') continue;
        final found = search(nested, depth + 1);
        if (found != null) return found;
      }
      return null;
    }

    return search(root, 0);
  }

  /// Whether a paginated payload says another page follows [requestedPage].
  static bool hasNextPage(dynamic payload, {required int requestedPage}) {
    if (payload is! Map) return false;
    final meta = nestedPagination(map(payload));
    if (meta == null) return false;
    final explicit = firstValue(meta, const ['has_more', 'hasMore']);
    if (explicit != null) return boolean(explicit);
    final current =
        integer(firstValue(meta, const ['current_page', 'page'])) ??
        requestedPage;
    final last = integer(
      firstValue(meta, const ['last_page', 'lastPage', 'total_pages']),
    );
    if (last != null) return current < last;
    final next = firstString(meta, const ['next_page_url', 'nextPageUrl']);
    return next != null;
  }

  static String idOf(dynamic value) {
    if (value is Map) {
      final parsed = map(value);
      return firstString(parsed, const ['id', 'value', '_id']) ?? '';
    }
    return string(value) ?? '';
  }

  static String humanizeKey(String key) {
    final words = key
        .replaceAll(RegExp(r'[_\-.]+'), ' ')
        .replaceAllMapped(RegExp(r'(?<=[a-z0-9])(?=[A-Z])'), (match) => ' ')
        .trim()
        .split(RegExp(r'\s+'));
    return words
        .where((word) => word.isNotEmpty)
        .map(
          (word) =>
              '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}',
        )
        .join(' ');
  }
}
