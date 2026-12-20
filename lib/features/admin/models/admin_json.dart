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
