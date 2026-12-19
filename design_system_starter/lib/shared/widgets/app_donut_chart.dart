import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// One slice of an [AppDonutChart].
@immutable
class DonutSegment {
  const DonutSegment({
    required this.value,
    required this.color,
    required this.label,
    this.featured = false,
  });

  final double value;
  final Color color;

  /// Used for the accessibility summary; slice percentage labels are not drawn.
  final String label;

  /// Whether this slice gets the wider treatment, spanning the full ring
  /// instead of only the inner band.
  final bool featured;
}

/// The dashboard's donut chart.
///
/// The design draws three concentric bands: a flat track, one featured slice
/// spanning the full width of it, and the remaining slices in a narrower band
/// inset from both edges. Slice percentages are not labelled — counts live in
/// the legend beneath the chart.
class AppDonutChart extends StatelessWidget {
  const AppDonutChart({
    super.key,
    required this.segments,
    required this.centerValue,
    required this.centerLabel,
    this.size,
  });

  final List<DonutSegment> segments;
  final String centerValue;
  final String centerLabel;
  final double? size;

  /// The white disc punched through the middle, 44/90.
  static const double _holeRatio = 44 / 90;

  /// Inner edge of the featured slice: flush with the white hole, so the
  /// featured colour fills the whole inner ring with no track strip.
  static const double _featuredInnerRatio = _holeRatio;

  /// Thickness of the featured slice, out to the outer edge (90/90).
  static const double _featuredThicknessRatio = 1 - _featuredInnerRatio;

  /// Inner edge of the remaining slices, 50/90. Shared with the empty band so
  /// both states leave the same track ring around the white "Total" circle.
  /// Closer to [_holeRatio] means a thinner ring.
  static const double _innerRatio = 50 / 90;

  /// Outer edge of the remaining slices, 82/90. Shared with the empty band.
  static const double _outerRatio = 82 / 90;

  /// Thickness of the remaining slices.
  static const double _thicknessRatio = _outerRatio - _innerRatio;

  @override
  Widget build(BuildContext context) {
    final diameter = size ?? 180.w;
    final radius = diameter / 2;

    final drawable = segments
        .where((segment) => segment.value > 0)
        .toList(growable: false);
    final total = drawable.fold<double>(0, (sum, s) => sum + s.value);

    // Empty board: either nothing to draw, or every slice is the empty fill.
    final isEmptyBoard =
        drawable.isEmpty ||
        total <= 0 ||
        drawable.every((s) => s.color == AppColors.chartEmptyFill);

    if (isEmptyBoard) {
      return _EmptyRing(
        diameter: diameter,
        innerRatio: _innerRatio,
        outerRatio: _outerRatio,
        holeRatio: _holeRatio,
        centerValue: centerValue,
        centerLabel: centerLabel,
      );
    }

    var featuredIndex = drawable.indexWhere((segment) => segment.featured);
    if (featuredIndex == -1) {
      featuredIndex = 0;
    }

    // Dual-band for populated data: featured slice spans the full ring, every
    // other slice sits in the narrower inner band.
    return SizedBox(
      width: diameter,
      height: diameter,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: diameter,
            height: diameter,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.chartTrack,
            ),
          ),
          _ring(
            diameter: diameter,
            innerRadius: radius * _featuredInnerRatio,
            thickness: radius * _featuredThicknessRatio,
            segments: drawable,
            total: total,
            featuredIndex: featuredIndex,
            drawFeatured: true,
          ),
          _ring(
            diameter: diameter,
            innerRadius: radius * _innerRatio,
            thickness: radius * _thicknessRatio,
            segments: drawable,
            total: total,
            featuredIndex: featuredIndex,
            drawFeatured: false,
          ),
          _CenterHole(diameter: diameter * _holeRatio),
          _CenterText(value: centerValue, label: centerLabel),
        ],
      ),
    );
  }

  /// Builds one of the two overlaid pie charts.
  ///
  /// Both are handed every segment, with the ones that belong to the other ring
  /// made transparent, so the two charts always agree on where each slice
  /// starts and no slice can drift between them.
  Widget _ring({
    required double diameter,
    required double innerRadius,
    required double thickness,
    required List<DonutSegment> segments,
    required double total,
    required int featuredIndex,
    required bool drawFeatured,
  }) {
    return SizedBox(
      width: diameter,
      height: diameter,
      child: PieChart(
        PieChartData(
          sectionsSpace: 0,
          centerSpaceRadius: innerRadius,
          startDegreeOffset: _startDegreeOffset(
            segments: segments,
            total: total,
            featuredIndex: featuredIndex,
          ),
          sections: [
            for (var index = 0; index < segments.length; index++)
              PieChartSectionData(
                value: segments[index].value,
                color: (index == featuredIndex) == drawFeatured
                    ? segments[index].color
                    : Colors.transparent,
                radius: thickness,
                showTitle: false,
                title: '',
              ),
          ],
        ),
      ),
    );
  }

  /// fl_chart measures from 3 o'clock clockwise, so 270 is the top. Backing the
  /// preceding slices and half the featured slice out of that centres the
  /// featured slice on twelve o'clock rather than starting it there.
  double _startDegreeOffset({
    required List<DonutSegment> segments,
    required double total,
    required int featuredIndex,
  }) {
    var sweepBefore = 0.0;
    for (var index = 0; index < featuredIndex; index++) {
      sweepBefore += segments[index].value / total * 360;
    }
    final featuredSweep = segments[featuredIndex].value / total * 360;
    return 270 - sweepBefore - featuredSweep / 2;
  }
}

/// Empty state: one continuous band in [AppColors.chartEmptyFill] between
/// [innerRatio] and [outerRatio], with the track colour left as the border on
/// both sides. No slices, so no seams or steps between bands.
class _EmptyRing extends StatelessWidget {
  const _EmptyRing({
    required this.diameter,
    required this.innerRatio,
    required this.outerRatio,
    required this.holeRatio,
    required this.centerValue,
    required this.centerLabel,
  });

  final double diameter;
  final double innerRatio;
  final double outerRatio;
  final double holeRatio;
  final String centerValue;
  final String centerLabel;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: diameter,
      height: diameter,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Track (outer border).
          Container(
            width: diameter,
            height: diameter,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.chartTrack,
            ),
          ),
          // Solid band out to its outer edge.
          Container(
            width: diameter * outerRatio,
            height: diameter * outerRatio,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.chartEmptyFill,
            ),
          ),
          // Track colour again for the inner border, up to the band's inner edge.
          Container(
            width: diameter * innerRatio,
            height: diameter * innerRatio,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.chartTrack,
            ),
          ),
          _CenterHole(diameter: diameter * holeRatio),
          _CenterText(value: centerValue, label: centerLabel),
        ],
      ),
    );
  }
}

/// The white "Total" disc, shared by the populated and empty charts.
class _CenterHole extends StatelessWidget {
  const _CenterHole({required this.diameter});

  final double diameter;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: const Color(0x1A000000), // #0000001A
            offset: Offset(0, 1.h),
            blurRadius: 28.r,
          ),
        ],
      ),
    );
  }
}

class _CenterText extends StatelessWidget {
  const _CenterText({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Figma: Figtree 700, 17/23, #0C1116, centred.
        Text(
          value,
          textAlign: TextAlign.center,
          style: AppTypography.headline.copyWith(
            color: AppColors.ink1,
            fontWeight: FontWeight.w700,
            letterSpacing: 0,
          ),
        ),
        SizedBox(height: 2.h),
        // Figma: Figtree 400, 14/14, #6E798B, centred.
        Text(
          label,
          textAlign: TextAlign.center,
          style: AppTypography.calloutSm.copyWith(
            color: AppColors.ink5,
            fontWeight: FontWeight.w400,
            height: 1,
            letterSpacing: 0,
          ),
        ),
      ],
    );
  }
}
