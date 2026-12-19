import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';

/// Maps scroll pixels to a 0–1 header collapse progress.
///
/// Progress stays at `0` until [collapseOffset] (content / sheet contacts the
/// app bar), then ramps to `1` over [blendRange] pixels of further scroll.
class AppHeaderScrollProgress {
  AppHeaderScrollProgress._();

  /// Default blend distance after contact for the soft ease-in.
  static const double defaultBlendRange = 32;

  static double fromPixels({
    required double pixels,
    required double collapseOffset,
    double blendRange = defaultBlendRange,
  }) {
    if (blendRange <= 0 || collapseOffset < 0) return 0;
    // [collapseOffset] may be 0 when [pixels] is already "distance past
    // contact" (e.g. profile navy-bottom measurement).
    // Stay resting until contact, then frost over [blendRange].
    return ((pixels - collapseOffset) / blendRange).clamp(0.0, 1.0);
  }
}

/// Scroll-aware chrome: resting solid colour → frosted white + blur + border.
///
/// [scrollProgress] `0` = [restingColor], `1` = white @ 75% with
/// `backdrop-filter: blur(32px)` and a `#EAECF0` bottom border.
///
/// Place this bar in a [Stack] above scrolling content so [BackdropFilter]
/// can sample the layer underneath.
class AppScrollFrostedHeaderChrome extends StatelessWidget {
  const AppScrollFrostedHeaderChrome({
    super.key,
    required this.scrollProgress,
    required this.child,
    this.restingColor = AppColors.profileHeaderBackground,
    this.topInset = 0,
    this.borderColor = AppColors.gray100,
    this.blurSigma = 32,
  });

  /// 0 = resting, 1 = fully frosted. Clamped internally.
  final double scrollProgress;

  /// Toolbar / content row (status inset is applied by this chrome).
  final Widget child;

  /// Solid fill when [scrollProgress] is 0.
  final Color restingColor;

  /// Status-bar padding painted with the same fill as the bar.
  final double topInset;

  /// Bottom border colour at progress 1 (Figma `#EAECF0`).
  final Color borderColor;

  /// Max Gaussian blur sigma at progress 1.
  final double blurSigma;

  /// Eased progress used for colour / blur lerps.
  double get _t {
    final raw = scrollProgress.clamp(0.0, 1.0);
    return Curves.easeInOut.transform(raw);
  }

  /// Border fades in late so it never shows over the resting navy.
  double get _borderT {
    final raw = scrollProgress.clamp(0.0, 1.0);
    return const Interval(0.8, 1.0).transform(raw);
  }

  @override
  Widget build(BuildContext context) {
    final raw = scrollProgress.clamp(0.0, 1.0);
    final t = _t;
    final borderT = _borderT;

    final frosted = AppColors.appBarFrostedBackground;
    final background = Color.lerp(restingColor, frosted, t)!;
    final resolvedBorder = borderColor.withValues(
      alpha: borderColor.a * borderT,
    );
    final sigma = blurSigma * t;

    Widget bar = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: topInset),
        DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(width: 1, color: resolvedBorder)),
          ),
          child: child,
        ),
      ],
    );

    if (sigma > 0) {
      bar = ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: ColoredBox(color: background, child: bar),
        ),
      );
    } else {
      bar = ColoredBox(color: background, child: bar);
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: raw < 0.5 ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: bar,
    );
  }

  /// Convenience for title / icon colour: white → ink as the bar frosts.
  static Color foregroundColor(double scrollProgress) {
    final t = Curves.easeInOut.transform(scrollProgress.clamp(0.0, 1.0));
    return Color.lerp(Colors.white, AppColors.ink1, t)!;
  }
}

/// Fill-only frosted surface for [AppBar.flexibleSpace] (status bar + toolbar).
///
/// Same lerp / blur / border as [AppScrollFrostedHeaderChrome], without owning
/// the toolbar row — use when the bar is a Material [AppBar].
class AppScrollFrostedHeaderSurface extends StatelessWidget {
  const AppScrollFrostedHeaderSurface({
    super.key,
    required this.scrollProgress,
    this.restingColor = AppColors.profileHeaderBackground,
    this.borderColor = AppColors.gray100,
    this.blurSigma = 32,
  });

  final double scrollProgress;
  final Color restingColor;
  final Color borderColor;
  final double blurSigma;

  @override
  Widget build(BuildContext context) {
    final raw = scrollProgress.clamp(0.0, 1.0);
    final t = Curves.easeInOut.transform(raw);
    final borderT = const Interval(0.8, 1.0).transform(raw);

    final background = Color.lerp(
      restingColor,
      AppColors.appBarFrostedBackground,
      t,
    )!;
    final resolvedBorder = borderColor.withValues(
      alpha: borderColor.a * borderT,
    );
    final sigma = blurSigma * t;

    Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        border: Border(
          bottom: BorderSide(width: 1, color: resolvedBorder),
        ),
      ),
      child: const SizedBox.expand(),
    );

    if (sigma > 0) {
      surface = ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: surface,
        ),
      );
    }

    return surface;
  }
}
