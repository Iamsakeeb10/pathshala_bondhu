import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/constants/app_assets.dart';
import '../../core/utils/avatar_url.dart';
import 'app_svg_icon.dart';

/// Circular employee avatar that falls back to the default SVG when there is no
/// photo, the API sends a placeholder (`no-photo.png`, etc.), or load fails.
///
/// [imageUrl] may be a remote URL or a bundled asset path (`assets/...`).
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.size,
  });

  final String name;
  final String? imageUrl;
  final double? size;

  bool get _isAsset =>
      imageUrl != null && imageUrl!.startsWith('assets/');

  @override
  Widget build(BuildContext context) {
    final resolvedSize = size ?? 48.w;
    final url = isUsableAvatarUrl(imageUrl) ? imageUrl : null;

    Widget buildFallback() => AppSvgIcon(
          asset: AppAssets.defaultAvatar,
          size: resolvedSize,
        );

    Widget image;
    if (url == null || url.isEmpty) {
      image = buildFallback();
    } else if (_isAsset) {
      image = Image.asset(
        url,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => buildFallback(),
      );
    } else {
      image = Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => buildFallback(),
      );
    }

    return ClipOval(
      child: SizedBox(
        width: resolvedSize,
        height: resolvedSize,
        child: image,
      ),
    );
  }
}
