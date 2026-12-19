import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// An SVG asset drawn at a square size, optionally recoloured.
///
/// Several exported icons carry a baked-in `fill` (the carousel chevrons ship
/// only in their disabled grey), so [color] overrides the asset's own fills
/// rather than tinting them.
class AppSvgIcon extends StatelessWidget {
  const AppSvgIcon({
    super.key,
    required this.asset,
    this.size,
    this.color,
    this.semanticsLabel,
  });

  final String asset;
  final double? size;
  final Color? color;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final resolvedSize = size ?? 24.w;

    return SvgPicture.asset(
      asset,
      width: resolvedSize,
      height: resolvedSize,
      semanticsLabel: semanticsLabel,
      colorFilter:
          color == null ? null : ColorFilter.mode(color!, BlendMode.srcIn),
    );
  }
}
