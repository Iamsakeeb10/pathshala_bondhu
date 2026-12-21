import '../../../core/network/api_exception.dart';

bool isAdminApiForbidden(Object error) =>
    error is ApiException && error.isForbidden;

String adminErrorText(Object error) {
  if (error is! ApiException) return error.toString();
  final message = error.message.trim();
  final lower = message.toLowerCase();
  final firstField = error.fieldErrors.values
      .expand((items) => items)
      .map((item) => item.trim())
      .firstWhere((item) => item.isNotEmpty, orElse: () => '');
  final generic =
      message.isEmpty ||
      lower == 'the given data was invalid.' ||
      lower == 'validation failed.' ||
      lower == 'please check the highlighted fields.';
  if (firstField.isNotEmpty && (generic || message.isEmpty)) return firstField;
  if (message.isNotEmpty) return message;
  return firstField;
}

String? adminFieldError(Object error, {List<String> fields = const []}) {
  if (error is! ApiException) return null;
  for (final field in fields) {
    final value = error.firstFieldError(field);
    if (value != null && value.trim().isNotEmpty) return value.trim();
  }
  for (final values in error.fieldErrors.values) {
    for (final value in values) {
      if (value.trim().isNotEmpty) return value.trim();
    }
  }
  return null;
}
