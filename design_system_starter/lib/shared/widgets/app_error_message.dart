import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// Inline validation / form error row with the Brickbox error icon.
class AppErrorMessage extends StatelessWidget {
  const AppErrorMessage({
    super.key,
    required this.message,
    this.style,
  });

  final String message;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final textStyle = (style ?? AppTypography.captionMd).copyWith(
      color: AppColors.error1,
      fontWeight: FontWeight.w400,
      height: 1.2,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SvgPicture.asset(
          AppAssets.error,
          width: 16.w,
          height: 16.w,
        ),
        SizedBox(width: 4.w),
        Expanded(
          child: Text(
            message,
            style: textStyle,
          ),
        ),
      ],
    );
  }
}
