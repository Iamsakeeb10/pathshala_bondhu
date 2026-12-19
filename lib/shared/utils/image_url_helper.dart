import '../../app/constants/api_constants.dart';

class ImageUrlHelper {
  ImageUrlHelper._(); // private constructor

  static String resolveAvatarUrl(String? avatar) {
    if (avatar == null || avatar.isEmpty) return '';

    // If already full URL, return as-is
    if (avatar.startsWith('http')) {
      // Cleartext is disabled; upgrade our own host to HTTPS if the API returns http://
      return avatar.replaceFirst(
        'http://pathshalabondhu.top',
        'https://pathshalabondhu.top',
      );
    }

    // Build full URL: baseUrl + /storage + avatar
    return '${ApiConstants.baseUrl.replaceAll('/api/v1', '')}/storage/$avatar';
  }
}
