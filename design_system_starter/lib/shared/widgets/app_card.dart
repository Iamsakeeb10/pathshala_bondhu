import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/theme/app_radius.dart';

/// The white rounded surface every dashboard panel sits on.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.borderRadius,
    this.backgroundColor,
    this.backdropBlur,
    this.underlay,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;

  /// Defaults to [AppRadius.xs] (dashboard list cards). Pass [AppRadius.md]
  /// for the floating summary card (Figma 16).
  final double? borderRadius;

  /// Card fill. Defaults to opaque white. Only meant to be set together with
  /// [backdropBlur] for the frosted-glass card.
  final Color? backgroundColor;

  /// Gaussian blur sigma for whatever is behind the card
  /// (Figma `backdrop-filter: blur(20px)` -> 20). Null or 0 keeps the
  /// original solid card, unchanged.
  final double? backdropBlur;

  /// Painted behind [child], clipped to the card radius. Non-frosted path only.
  ///
  /// Used by the summary card to fake the glass look with an opaque gradient
  /// so scroll never drops a live [BackdropFilter] sample.
  final Widget? underlay;

  bool get _isFrosted => (backdropBlur ?? 0) > 0;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius ?? AppRadius.xs);

    if (_isFrosted) {
      return _buildFrosted(radius);
    }

    // Solid (non-frosted) path — optional [underlay] sits behind content.
    return Container(
      margin: margin,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.white,
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            offset: Offset(0, 4.h),
            blurRadius: 10.r,
          ),
        ],
      ),
      child: Stack(
        children: [
          if (underlay != null)
            Positioned(top: 0, left: 0, right: 0, child: underlay!),
          _content(radius),
        ],
      ),
    );
  }

  Widget _content(BorderRadius radius) {
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(padding: padding ?? EdgeInsets.all(12.w), child: child),
      ),
    );
  }

  Widget _buildFrosted(BorderRadius radius) {
    final blur = backdropBlur!;

    return Container(
      margin: margin,
      // Shadow stays on the outer box so the clip below doesn't cut it.
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: const Color(0x0A000000), // Figma #0000000A
            offset: Offset(0, 4.h),
            blurRadius: 10.r,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: ColoredBox(
            color: backgroundColor ?? Colors.white,
            child: _content(radius),
          ),
        ),
      ),
    );
  }
}
