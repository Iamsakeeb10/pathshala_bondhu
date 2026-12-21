import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../app/theme/app_radius.dart';
import '../utils/app_colors.dart';
import '../utils/image_url_helper.dart';

/// Displays the school logo with a school icon fallback.
class SchoolLogo extends StatelessWidget {
  final String? logoUrl;
  final double size;

  const SchoolLogo({super.key, this.logoUrl, this.size = 44});

  @override
  Widget build(BuildContext context) {
    final url = ImageUrlHelper.resolveLogoUrl(logoUrl);
    final dimension = size.w;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: url.isEmpty
          ? _fallback(context, dimension)
          : Image.network(
              url,
              width: dimension,
              height: dimension,
              fit: BoxFit.cover,
              errorBuilder: (context, _, __) => _fallback(context, dimension),
            ),
    );
  }

  Widget _fallback(BuildContext context, double dimension) {
    return Container(
      width: dimension,
      height: dimension,
      color: Theme.of(context).brightness == Brightness.dark
          ? AppColors.borderDark
          : AppColors.lightSage,
      child: Icon(
        Icons.school_outlined,
        size: (size * 0.5).sp,
        color: AppColors.primary,
      ),
    );
  }
}
