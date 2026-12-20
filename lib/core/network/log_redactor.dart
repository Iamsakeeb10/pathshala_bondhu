import 'package:dio/dio.dart';

class LogRedactor {
  static const String _mask = '[redacted]';

  static const Set<String> _sensitiveKeys = {
    'authorization',
    'token',
    'accesstoken',
    'refreshtoken',
    'password',
    'currentpassword',
    'passwordconfirmation',
    'newpassword',
    'deviceid',
    'fcmtoken',
    'email',
    'phone',
    'mobile',
    'parentid',
    'nid',
    'secret',
  };

  static dynamic redact(dynamic value, {int depth = 0}) {
    if (depth > 8) return '[truncated]';
    if (value == null || value is num || value is bool) return value;
    if (value is FormData) return _redactFormData(value);
    if (value is Map) {
      final result = <String, dynamic>{};
      value.forEach((key, item) {
        final name = key.toString();
        result[name] = _isSensitive(name)
            ? _mask
            : redact(item, depth: depth + 1);
      });
      return result;
    }
    if (value is Iterable) {
      return value
          .map((item) => redact(item, depth: depth + 1))
          .toList(growable: false);
    }
    final text = value.toString();
    if (text.length > 500) return '${text.substring(0, 500)}...';
    return text;
  }

  static dynamic _redactFormData(FormData formData) {
    final fields = <String, dynamic>{};
    for (final entry in formData.fields) {
      fields[entry.key] = _isSensitive(entry.key)
          ? _mask
          : (entry.value.length > 500
                ? '${entry.value.substring(0, 500)}...'
                : entry.value);
    }
    final files = formData.files
        .map((entry) => {'field': entry.key, 'filename': entry.value.filename})
        .toList(growable: false);
    return {'fields': fields, 'files': files};
  }

  static bool _isSensitive(String key) {
    final normalized = key.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    if (_sensitiveKeys.contains(normalized)) return true;
    return normalized.endsWith('password') ||
        normalized.endsWith('token') ||
        normalized.endsWith('secret');
  }
}
