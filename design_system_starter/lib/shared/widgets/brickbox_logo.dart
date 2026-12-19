import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/constants/app_assets.dart';

/// Brickbox logo mark with optional tagline.
///
/// Uses the Figma-exported SVG (`194×93`) which includes the wordmark and
/// tagline. Asset path is centralized in [AppAssets.logoSvg].
class BrickboxLogo extends StatelessWidget {
  const BrickboxLogo({
    super.key,
    this.width,
    this.height,
  });

  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      AppAssets.logoSvg,
      width: width ?? 194.w,
      height: height ?? 93.h,
      fit: BoxFit.contain,
    );
  }
}
