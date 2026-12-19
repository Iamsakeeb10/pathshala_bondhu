import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// One entry of an [AppMetricLegend].
@immutable
class AppMetricLegendEntry {
  const AppMetricLegendEntry({
    required this.color,
    required this.value,
    required this.label,
    this.onTap,
  });

  final Color color;
  final String value;
  final String label;

  /// When set, the entry becomes a tap target (e.g. open a status drill-down).
  final VoidCallback? onTap;
}

/// The colour-keyed figures beneath a chart.
///
/// Equal-width columns. First columns are left-aligned with a divider after
/// them. The last column (Absent / Early Exit) is right-aligned as one unit —
/// divider + fixed-width legend — so that divider and the bars line up across
/// rows despite different label lengths.
///
/// Order (dashboard): On Time | Late Entry | Absent /
/// On Leave | Day Off | Early Exit.
class AppMetricLegend extends StatelessWidget {
  const AppMetricLegend({
    super.key,
    required this.entries,
    this.maxColumns = 3,
  });

  final List<AppMetricLegendEntry> entries;
  final int maxColumns;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const SizedBox.shrink();
    }

    final textScaler = MediaQuery.textScalerOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        // Six dashboard statuses always use a 2×3 grid. Other callers keep a
        // light responsive fallback.
        final int columns;
        if (entries.length == 6) {
          columns = 3;
        } else if (constraints.maxWidth.isFinite) {
          columns = (constraints.maxWidth / 88.w).floor().clamp(1, maxColumns);
        } else {
          // Unbounded width: avoid floor() on infinity.
          columns = entries.length.clamp(1, maxColumns);
        }

        final rows = <List<AppMetricLegendEntry?>>[];
        for (var start = 0; start < entries.length; start += columns) {
          final end = (start + columns).clamp(0, entries.length);
          rows.add([
            ...entries.sublist(start, end),
            ...List<AppMetricLegendEntry?>.filled(
              columns - (end - start),
              null,
            ),
          ]);
        }

        // Shared width for last-column legends (Absent / Early Exit).
        final endEntries = <AppMetricLegendEntry>[
          for (final row in rows)
            if (row.isNotEmpty && row.last != null) row.last!,
        ];

        double? endContentWidth;
        if (columns > 1) {
          endContentWidth = _measureEndColumnWidth(endEntries, textScaler);

          // Never let the end block exceed the space its column really has,
          // otherwise the inner Row overflows on narrow screens / big fonts.
          if (constraints.maxWidth.isFinite) {
            final middleDividers = math.max(columns - 2, 0);
            final dividerWidth = 1 + 16.w; // 1px line + 8.w margin each side
            final columnWidth =
                (constraints.maxWidth - middleDividers * dividerWidth) /
                columns;
            final leadingDivider = 1 + 8.w; // line + right margin
            final maxAllowed = math.max(columnWidth - leadingDivider, 0.0);
            endContentWidth = math.min(endContentWidth, maxAllowed);
          }
        }

        // 1.0 at default text size, grows with the user's font scale so the
        // bar / divider keep matching the text height.
        final scaleFactor = math.max(textScaler.scale(1.0), 1.0);

        return Column(
          children: [
            for (var rowIndex = 0; rowIndex < rows.length; rowIndex++)
              Padding(
                padding: EdgeInsets.only(top: rowIndex == 0 ? 0 : 16.h),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var col = 0; col < columns; col++) ...[
                        // Divider before middle columns only. The divider
                        // before Absent / Early Exit lives inside that
                        // right-aligned block.
                        if (col > 0 && col < columns - 1)
                          _Divider(
                            visible: rows[rowIndex][col] != null,
                            scaleFactor: scaleFactor,
                          ),
                        Expanded(
                          child: rows[rowIndex][col] == null
                              ? const SizedBox.shrink()
                              : _Entry(
                                  entry: rows[rowIndex][col]!,
                                  alignEnd: col == columns - 1 && columns > 1,
                                  showLeadingDivider:
                                      col == columns - 1 && columns > 1,
                                  fixedContentWidth: col == columns - 1
                                      ? endContentWidth
                                      : null,
                                  scaleFactor: scaleFactor,
                                ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Bar + gap + max(value, label) text width across [entries].
double _measureEndColumnWidth(
  List<AppMetricLegendEntry> entries,
  TextScaler textScaler,
) {
  if (entries.isEmpty) return 88.w;

  final valueStyle = AppTypography.headline.copyWith(
    fontWeight: FontWeight.w700,
  );
  final labelStyle = AppTypography.calloutSm.copyWith(
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  var textWidth = 0.0;
  for (final entry in entries) {
    final valuePainter = TextPainter(
      text: TextSpan(text: entry.value, style: valueStyle),
      maxLines: 1,
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
    )..layout();
    final labelPainter = TextPainter(
      text: TextSpan(text: entry.label, style: labelStyle),
      maxLines: 1,
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
    )..layout();
    final widest = valuePainter.width > labelPainter.width
        ? valuePainter.width
        : labelPainter.width;
    if (widest > textWidth) textWidth = widest;
  }

  // Bar (7) + gap (8) + text; small pad so glyphs are not clipped.
  return 7.w + 8.w + textWidth + 2.w;
}

class _Divider extends StatelessWidget {
  const _Divider({required this.visible, required this.scaleFactor});

  final bool visible;
  final double scaleFactor;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 1,
        height: 30.h * scaleFactor,
        margin: EdgeInsets.symmetric(horizontal: 8.w),
        color: visible ? AppColors.ink11 : Colors.transparent,
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry({
    required this.entry,
    required this.scaleFactor,
    this.alignEnd = false,
    this.showLeadingDivider = false,
    this.fixedContentWidth,
  });

  final AppMetricLegendEntry entry;

  /// Font-scale multiplier (1.0 at default text size).
  final double scaleFactor;

  /// When true (last column), pack content to the trailing edge.
  final bool alignEnd;

  /// Last column only: divider travels with the right-aligned legend block.
  final bool showLeadingDivider;

  /// Shared width for end-aligned cells so bars line up across rows.
  final double? fixedContentWidth;

  @override
  Widget build(BuildContext context) {
    final textColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          entry.value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.headline.copyWith(
            color: AppColors.ink1,
            fontWeight: FontWeight.w700,
          ),
        ),
        // Figma: Figtree 400, 14/20, #6E798B.
        Text(
          entry.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.calloutSm.copyWith(
            color: AppColors.ink5,
            fontWeight: FontWeight.w400,
            letterSpacing: 0,
          ),
        ),
      ],
    );

    final bar = Container(
      width: 7.w,
      height: 31.h * scaleFactor,
      decoration: BoxDecoration(
        color: entry.color,
        borderRadius: BorderRadius.circular(4.r),
      ),
    );

    final Widget content;
    if (alignEnd && fixedContentWidth != null) {
      // Divider + legend as one end-aligned unit (Absent / Early Exit).
      content = Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (showLeadingDivider)
            Container(
              width: 1,
              height: 30.h * scaleFactor,
              margin: EdgeInsetsDirectional.only(end: 8.w),
              color: AppColors.ink11,
            ),
          SizedBox(
            width: fixedContentWidth,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                bar,
                SizedBox(width: 8.w),
                Expanded(child: textColumn),
              ],
            ),
          ),
        ],
      );
    } else {
      content = Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          bar,
          SizedBox(width: 8.w),
          Expanded(child: textColumn),
        ],
      );
    }

    final child = alignEnd
        ? Align(alignment: AlignmentDirectional.centerEnd, child: content)
        : content;

    final onTap = entry.onTap;
    if (onTap == null) {
      return child;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4.r),
        child: child,
      ),
    );
  }
}
