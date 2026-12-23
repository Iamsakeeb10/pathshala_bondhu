import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../app/theme/providers/header_theme_provider.dart';
import '../utils/app_colors.dart';
import 'loading_shimmer.dart';

/// Greeting header used on the admin, parent, and teacher home screens.
///
/// Shows a soft sage backdrop with a mosque silhouette, a circular school
/// badge, the date/greeting row, the user name, the school name, and actions.
/// The bottom edge is a single flowing S-wave: deep on the left, lifting
/// toward the mosque on the right, with two echo ribbons layered above it.
class DashboardHeader extends StatelessWidget {
  final String greeting;
  final String dateLabel;
  final String name;
  final String subtitle;
  final Widget? leading;

  /// Horizontal room reserved for a leading button pinned outside the header.
  final double leadingSpacer;
  final List<Widget> actions;

  /// Time-of-day look; falls back to the clock when omitted.
  final DashboardHeaderPeriod? period;

  const DashboardHeader({
    super.key,
    required this.greeting,
    required this.dateLabel,
    required this.name,
    required this.subtitle,
    this.leading,
    this.leadingSpacer = 0,
    this.actions = const [],
    this.period,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedPeriod = period ?? dashboardHeaderPeriodFor(DateTime.now());
    final palette = _DashboardHeaderPalette.of(context, resolvedPeriod);
    final muted = palette.muted;
    final ink = palette.ink;

    return _DashboardHeaderFrame(
      period: resolvedPeriod,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (leading != null) ...[
            leading!,
            SizedBox(width: 8.w),
          ] else if (leadingSpacer > 0)
            SizedBox(width: leadingSpacer),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 13.sp,
                      color: muted,
                    ),
                    SizedBox(width: 5.w),
                    Expanded(
                      child: Text(
                        '$greeting · $dateLabel',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: muted,
                          height: 1.15,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                    letterSpacing: -0.4,
                    color: ink,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w500,
                    color: muted,
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ),
          for (final action in actions) ...[SizedBox(width: 8.w), action],
        ],
      ),
    );
  }
}

/// Loading placeholder for [DashboardHeader] so the home shell keeps the
/// same look while the session or dashboard is loading.
class DashboardHeaderSkeleton extends StatelessWidget {
  const DashboardHeaderSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return _DashboardHeaderFrame(
      period: dashboardHeaderPeriodFor(DateTime.now()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          LoadingShimmer(
            width: 150.w,
            height: 12.h,
            borderRadius: BorderRadius.circular(6.r),
          ),
          SizedBox(height: 6.h),
          LoadingShimmer(
            width: 170.w,
            height: 22.h,
            borderRadius: BorderRadius.circular(6.r),
          ),
          SizedBox(height: 6.h),
          LoadingShimmer(
            width: 120.w,
            height: 12.h,
            borderRadius: BorderRadius.circular(6.r),
          ),
        ],
      ),
    );
  }
}

/// Colors for one time-of-day header look.
class _DashboardHeaderPalette {
  final Color backdrop;
  final Color silhouette;
  final Color wave;
  final Color hill;
  final Color bird;
  final Color ink;
  final Color muted;

  const _DashboardHeaderPalette({
    required this.backdrop,
    required this.silhouette,
    required this.wave,
    required this.hill,
    required this.bird,
    required this.ink,
    required this.muted,
  });

  static _DashboardHeaderPalette of(
    BuildContext context,
    DashboardHeaderPeriod period,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    switch (period) {
      case DashboardHeaderPeriod.morning:
        return isDark
            ? const _DashboardHeaderPalette(
                backdrop: Color(0xFF2E3324),
                silhouette: Color(0x24FFB74D),
                wave: Color(0x1AFFB74D),
                hill: Color(0x26FFB74D),
                bird: Color(0x52FFE0B2),
                ink: Color(0xFFFFF9EE),
                muted: Color(0xFFDDD3B8),
              )
            : const _DashboardHeaderPalette(
                backdrop: Color(0xFFFBF2E2),
                silhouette: Color(0x29D97706),
                wave: Color(0x2EF59E0B),
                hill: Color(0x3DFB923C),
                bird: Color(0x66B45309),
                ink: Color(0xFF2F2A1F),
                muted: Color(0xFF786B57),
              );
      case DashboardHeaderPeriod.afternoon:
        return _DashboardHeaderPalette(
          backdrop: isDark ? const Color(0xFF243A2B) : const Color(0xFFE6F1E3),
          silhouette: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : AppColors.primary.withValues(alpha: 0.11),
          wave: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : AppColors.primary.withValues(alpha: 0.14),
          hill: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : AppColors.primary.withValues(alpha: 0.26),
          bird: isDark
              ? Colors.white.withValues(alpha: 0.16)
              : AppColors.primary.withValues(alpha: 0.28),
          ink: AppColors.inkOf(context),
          muted: AppColors.mutedOf(context),
        );
      case DashboardHeaderPeriod.evening:
        return isDark
            ? const _DashboardHeaderPalette(
                backdrop: Color(0xFF111D16),
                silhouette: Color(0x1FFFFFFF),
                wave: Color(0x14FFFFFF),
                hill: Color(0x24FFFFFF),
                bird: Color(0x4DFFFFFF),
                ink: Color(0xFFF5F8F2),
                muted: Color(0xFFB2C2B3),
              )
            : const _DashboardHeaderPalette(
                backdrop: Color(0xFF1B2B21),
                silhouette: Color(0x1AFFFFFF),
                wave: Color(0x12FFFFFF),
                hill: Color(0x1FFFFFFF),
                bird: Color(0x47FFFFFF),
                ink: Color(0xFFF7FAF4),
                muted: Color(0xFFBFCEBF),
              );
    }
  }
}

/// Shared backdrop, mosque drawing, and curved bottom clip.
class _DashboardHeaderFrame extends StatelessWidget {
  final Widget child;
  final DashboardHeaderPeriod period;

  const _DashboardHeaderFrame({required this.child, required this.period});

  @override
  Widget build(BuildContext context) {
    final statusBarHeight = MediaQuery.of(context).padding.top;
    final palette = _DashboardHeaderPalette.of(context, period);
    final statusBarStyle =
        ThemeData.estimateBrightnessForColor(palette.backdrop) ==
            Brightness.dark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: statusBarStyle,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : MediaQuery.sizeOf(context).width;
          final curveBand = _headerCurveBand(width);
          return SizedBox(
            height: dashboardHeaderHeight(context, width),
            child: ClipPath(
              clipper: const _DashboardHeaderClipper(),
              child: Stack(
                children: [
                  Positioned.fill(child: ColoredBox(color: palette.backdrop)),
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _DashboardBackdropPainter(
                        silhouette: palette.silhouette,
                        wave: palette.wave,
                        hill: palette.hill,
                        bird: palette.bird,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      16.w,
                      statusBarHeight + _headerTopPadding,
                      16.w,
                      curveBand + _headerBottomPadding,
                    ),
                    child: SizedBox(
                      height: _headerContentHeight,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: child,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Room for the greeting, name, and school lines.
///
/// Sized with `.sp` so the text block stays taller than the scaled type on
/// short screens, where `.h` shrinks faster than the header copy.
double get _headerContentHeight {
  final textBlock = 72.sp;
  final leading = _headerLeadingSize;
  return textBlock > leading ? textBlock : leading;
}

double get _headerTopPadding => 14.h;
double get _headerBottomPadding => 6.h;
double get _headerLeadingSize => 40.w;
double _headerLeadingTop(BuildContext context) {
  final statusBarHeight = MediaQuery.of(context).padding.top;
  return statusBarHeight +
      _headerTopPadding +
      (_headerContentHeight - _headerLeadingSize) / 2;
}

/// Total height of [DashboardHeader] for the given [width].
double dashboardHeaderHeight(BuildContext context, double width) {
  final statusBarHeight = MediaQuery.of(context).padding.top;
  return statusBarHeight +
      _headerTopPadding +
      _headerContentHeight +
      _headerCurveBand(width) +
      _headerBottomPadding;
}

/// Clips the home header to the S-wave bottom edge.
class _DashboardHeaderClipper extends CustomClipper<Path> {
  const _DashboardHeaderClipper();

  @override
  Path getClip(Size size) => _dashboardHeaderShape(size);

  @override
  bool shouldReclip(covariant _DashboardHeaderClipper oldClipper) => false;
}

/// Vertical room under the greeting for the curved header bottom.
double _headerCurveBand(double width) => width * 0.11;

/// Shape of one S-wave, as "drops" inside the curve band.
///
/// 0 is the top of the band and 1 is the bottom of the header. [start] is the
/// left edge, [c1] and [c2] are the control points, [end] is the right edge.
typedef _Wave = ({double start, double c1, double c2, double end});

/// The clipped bottom edge. Change these four values to reshape the header.
const _Wave _edgeWave = (start: 0.55, c1: 1.45, c2: -0.35, end: 0.25);

/// Echo ribbons sitting above the edge.
const _Wave _softWave = (start: 0.25, c1: 1.00, c2: -0.75, end: -0.25);
const _Wave _strongWave = (start: 0.42, c1: 1.25, c2: -0.55, end: 0.03);

double _waveY(Size size, double drop) {
  final band = _headerCurveBand(size.width);
  return size.height - band + drop * band;
}

/// Header outline: square top, S-wave along the bottom.
Path _dashboardHeaderShape(Size size) {
  final w = size.width;
  double y(double drop) => _waveY(size, drop);

  return Path()
    ..moveTo(0, 0)
    ..lineTo(w, 0)
    ..lineTo(w, y(_edgeWave.end))
    ..cubicTo(
      w * 0.62,
      y(_edgeWave.c2),
      w * 0.28,
      y(_edgeWave.c1),
      0,
      y(_edgeWave.start),
    )
    ..close();
}

/// Closed band between [top] and the clipped bottom edge.
Path _ribbon(Size size, _Wave top) {
  final w = size.width;
  double y(double drop) => _waveY(size, drop);

  return Path()
    ..moveTo(0, y(top.start))
    ..cubicTo(w * 0.28, y(top.c1), w * 0.62, y(top.c2), w, y(top.end))
    ..lineTo(w, y(_edgeWave.end))
    ..cubicTo(
      w * 0.62,
      y(_edgeWave.c2),
      w * 0.28,
      y(_edgeWave.c1),
      0,
      y(_edgeWave.start),
    )
    ..close();
}

class _DashboardBackdropPainter extends CustomPainter {
  final Color silhouette;
  final Color wave;
  final Color hill;
  final Color bird;

  const _DashboardBackdropPainter({
    required this.silhouette,
    required this.wave,
    required this.hill,
    required this.bird,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final band = _headerCurveBand(w);
    final ground = h - band - 4;
    final paint = Paint()
      ..color = silhouette
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final cx = w * 0.79;
    final domeBase = ground - 26;

    // Base wall behind the domes, extended down so it meets the wave.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * 0.56, ground - 30, w + 8, h),
        const Radius.circular(3),
      ),
      paint,
    );

    // Central onion dome.
    final bigDome = Path()
      ..moveTo(cx - 30, domeBase)
      ..cubicTo(
        cx - 38,
        domeBase - 24,
        cx - 16,
        domeBase - 42,
        cx,
        domeBase - 56,
      )
      ..cubicTo(
        cx + 16,
        domeBase - 42,
        cx + 38,
        domeBase - 24,
        cx + 30,
        domeBase,
      )
      ..close();
    canvas.drawPath(bigDome, paint);
    canvas.drawRect(
      Rect.fromLTRB(cx - 34, domeBase - 4, cx + 34, domeBase + 4),
      paint,
    );
    // Spire.
    canvas.drawRect(
      Rect.fromLTRB(cx - 1.5, domeBase - 70, cx + 1.5, domeBase - 54),
      paint,
    );
    canvas.drawCircle(Offset(cx, domeBase - 72), 3, paint);

    // Side domes.
    for (final offset in [-56.0, 56.0]) {
      final dx = cx + offset;
      final small = Path()
        ..moveTo(dx - 16, domeBase)
        ..cubicTo(
          dx - 22,
          domeBase - 14,
          dx - 9,
          domeBase - 25,
          dx,
          domeBase - 34,
        )
        ..cubicTo(
          dx + 9,
          domeBase - 25,
          dx + 22,
          domeBase - 14,
          dx + 16,
          domeBase,
        )
        ..close();
      canvas.drawPath(small, paint);
      canvas.drawRect(
        Rect.fromLTRB(dx - 18, domeBase - 3, dx + 18, domeBase + 3),
        paint,
      );
    }

    // Minarets.
    void minaret(double x, double height) {
      canvas.drawRect(
        Rect.fromLTRB(x - 4, ground - height, x + 4, ground),
        paint,
      );
      canvas.drawRect(
        Rect.fromLTRB(x - 6, ground - height + 12, x + 6, ground - height + 17),
        paint,
      );
      canvas.drawCircle(Offset(x, ground - height - 1), 6, paint);
      canvas.drawPath(
        Path()
          ..moveTo(x - 4, ground - height - 5)
          ..lineTo(x, ground - height - 14)
          ..lineTo(x + 4, ground - height - 5)
          ..close(),
        paint,
      );
    }

    minaret(w * 0.95, 62);
    minaret(w * 0.6, 46);

    // Small birds.
    final birdPaint = Paint()
      ..color = bird
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    void birdShape(Offset center, double span) {
      final path = Path()
        ..moveTo(center.dx - span, center.dy)
        ..quadraticBezierTo(
          center.dx - span * 0.4,
          center.dy - span * 0.55,
          center.dx,
          center.dy,
        )
        ..quadraticBezierTo(
          center.dx + span * 0.4,
          center.dy - span * 0.55,
          center.dx + span,
          center.dy,
        );
      canvas.drawPath(path, birdPaint);
    }

    birdShape(Offset(w * 0.67, h * 0.32), 7);
    birdShape(Offset(w * 0.72, h * 0.24), 5);

    // Layered ribbons that echo the bottom edge.
    final wavePaint = Paint()
      ..color = wave
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    canvas.drawPath(_ribbon(size, _softWave), wavePaint);

    final hillPaint = Paint()
      ..color = hill
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    canvas.drawPath(_ribbon(size, _strongWave), hillPaint);
  }

  @override
  bool shouldRepaint(covariant _DashboardBackdropPainter oldDelegate) {
    return oldDelegate.silhouette != silhouette ||
        oldDelegate.wave != wave ||
        oldDelegate.hill != hill ||
        oldDelegate.bird != bird;
  }
}

/// Places [header] above the body and collapses it as the body scrolls away.
///
/// [bodyBuilder] receives the curved-edge overlap as its top inset so content
/// scrolls under the wave. [leading] stays pinned at the top-left while the
/// rest of the header slides off screen.
class DashboardHeaderLayout extends StatefulWidget {
  final Widget header;
  final Widget? leading;
  final Widget Function(BuildContext context, double topInset) bodyBuilder;

  const DashboardHeaderLayout({
    super.key,
    required this.header,
    this.leading,
    required this.bodyBuilder,
  });

  @override
  State<DashboardHeaderLayout> createState() => _DashboardHeaderLayoutState();
}

class _DashboardHeaderLayoutState extends State<DashboardHeaderLayout>
    with SingleTickerProviderStateMixin {
  static const Duration _animationDuration = Duration(milliseconds: 420);
  static const Curve _animationCurve = Curves.easeInOutCubic;
  static const double _scrollThreshold = 28;

  late final AnimationController _revealController;
  bool _hidden = false;
  int _lastDirection = 0;
  double _directionAccum = 0;

  @override
  void initState() {
    super.initState();
    _revealController = AnimationController(
      vsync: this,
      duration: _animationDuration,
      value: 1,
    );
  }

  @override
  void dispose() {
    _revealController.dispose();
    super.dispose();
  }

  void _setHidden(bool hidden) {
    if (_hidden == hidden) return;
    _hidden = hidden;
    _directionAccum = 0;
    _revealController.animateTo(
      hidden ? 0 : 1,
      duration: _animationDuration,
      curve: _animationCurve,
    );
  }

  void _handleScroll(ScrollMetrics metrics, int depth, double delta) {
    if (depth != 0) return;
    if (metrics.axis != Axis.vertical) return;
    if (metrics.pixels <= 0.5) {
      _directionAccum = 0;
      _lastDirection = 0;
      _setHidden(false);
      return;
    }
    if (delta.abs() <= 0.01) return;
    final direction = delta > 0 ? 1 : -1;
    if (direction != _lastDirection) {
      _lastDirection = direction;
      _directionAccum = 0;
    }
    _directionAccum += delta.abs();
    if (_directionAccum < _scrollThreshold) return;
    _directionAccum = 0;
    _setHidden(direction > 0);
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (notification is ScrollStartNotification) {
      _lastDirection = 0;
      _directionAccum = 0;
    }
    if (notification is ScrollUpdateNotification) {
      final delta = notification.scrollDelta ?? 0;
      _handleScroll(notification.metrics, notification.depth, delta);
    } else if (notification is OverscrollNotification &&
        notification.overscroll < 0) {
      _setHidden(false);
    } else if (notification is ScrollEndNotification) {
      if (notification.metrics.pixels <= 0.5) _setHidden(false);
    }
    return false;
  }

  bool _onScrollMetricsNotification(ScrollMetricsNotification notification) {
    if (notification.depth != 0) return false;
    if (notification.metrics.axis != Axis.vertical) return false;
    if (notification.metrics.pixels <= 0.5) _setHidden(false);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final headerHeight = dashboardHeaderHeight(context, width);
        final overlap = _headerCurveBand(width);
        final pageColor = Theme.of(context).scaffoldBackgroundColor;
        final scrimHeight =
            _headerLeadingTop(context) + _headerLeadingSize + 12.h;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final body = NotificationListener<ScrollMetricsNotification>(
          onNotification: _onScrollMetricsNotification,
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScrollNotification,
            child: widget.bodyBuilder(context, overlap),
          ),
        );

        return AnimatedBuilder(
          animation: _revealController,
          child: body,
          builder: (context, child) {
            final reveal = _revealController.value;
            final hiddenProgress = 1 - reveal;
            final hidden = reveal <= 0.001;

            return Stack(
              fit: StackFit.expand,
              children: [
                Positioned(
                  top: headerHeight * reveal - overlap,
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: child!,
                ),
                if (hiddenProgress > 0.001)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: IgnorePointer(
                      child: Opacity(
                        opacity: Curves.easeOut.transform(hiddenProgress),
                        child: Container(
                          height: scrimHeight,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                pageColor,
                                pageColor.withValues(alpha: 0.88),
                                pageColor.withValues(alpha: 0),
                              ],
                              stops: const [0, 0.58, 1],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  top: -headerHeight * hiddenProgress,
                  left: 0,
                  right: 0,
                  child: IgnorePointer(
                    ignoring: hidden,
                    child: ExcludeSemantics(
                      excluding: hidden,
                      child: widget.header,
                    ),
                  ),
                ),
                if (widget.leading != null)
                  Positioned(
                    top: _headerLeadingTop(context),
                    left: 16.w,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: hiddenProgress <= 0.001
                            ? null
                            : [
                                BoxShadow(
                                  color: Colors.black.withValues(
                                    alpha:
                                        (isDark ? 0.42 : 0.2) * hiddenProgress,
                                  ),
                                  blurRadius: 8 + 6 * hiddenProgress,
                                  offset: Offset(0, 2 + 3 * hiddenProgress),
                                ),
                              ],
                      ),
                      child: widget.leading,
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}
