import '../../app/constants/api_constants.dart';

class ImageUrlHelper {
  ImageUrlHelper._(); // private constructor

  static String resolveAvatarUrl(String? avatar) => resolveStorageUrl(avatar);

  static String resolveLogoUrl(String? logo) => resolveStorageUrl(logo);

  static String resolveStorageUrl(String? path) {
    final value = path?.trim() ?? '';
    if (value.isEmpty) return '';

    // If already full URL, return as-is
    if (value.startsWith('http')) {
      // Cleartext is disabled; upgrade our own host to HTTPS if the API returns http://
      return value.replaceFirst(
        'http://pathshalabondhu.top',
        'https://pathshalabondhu.top',
      );
    }

    final origin = ApiConstants.baseUrl.replaceAll('/api/v1', '');
    if (value.startsWith('/')) return '$origin$value';
    if (value.startsWith('storage/')) return '$origin/$value';
    return '$origin/storage/$value';
  }
}
