import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../app/theme/app_radius.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/dashboard_widgets.dart';
import '../../models/progress_models.dart';
import '../../utils/progress_format.dart';

/// Header card with score, rank, and days rated.
class ProgressScoreCard extends StatelessWidget {
  final num? score;
  final int? rank;
  final int daysRated;
  final String? caption;

  const ProgressScoreCard({
    super.key,
    required this.score,
    this.rank,
    this.daysRated = 0,
    this.caption,
  });

  @override
  Widget build(BuildContext context) {
    return _CompactProgressScoreCard(this);
  }
}

/// Progress card matching the child progress mock: score ring, two lines,
/// and a merit-rank badge, or a dashed clock ring when nothing is rated.
class _CompactProgressScoreCard extends StatelessWidget {
  final ProgressScoreCard card;

  const _CompactProgressScoreCard(this.card);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rated = card.score != null;
    final note = card.caption?.trim() ?? '';
    final title = rated
        ? (note.isNotEmpty ? note : l10n.translate('progress_today'))
        : l10n.translate('progress_not_rated_today');
    final subtitle = rated
        ? _daysRatedLabel(l10n, card.daysRated)
        : l10n.translate('progress_empty_home_hint');

    if (!rated) {
      return ProgressEmptyCard(title: title, subtitle: subtitle);
    }

    return Container(
      height: 96.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: dashboardCardDecoration(context),
      child: Row(
        children: [
          _HomeScoreRing(score: card.score),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 19.sp,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                    color: AppColors.inkOf(context),
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.sp,
                    height: 1.3,
                    color: AppColors.mutedOf(context),
                  ),
                ),
              ],
            ),
          ),
          if (card.rank != null) ...[
            SizedBox(width: 12.w),
            _MeritRankBadge(rank: card.rank!),
          ],
        ],
      ),
    );
  }
}

/// Shared empty progress card: dashed clock ring, title, and one hint line.
class ProgressEmptyCard extends StatelessWidget {
  final String? title;
  final String? subtitle;

  const ProgressEmptyCard({super.key, this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      height: 96.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: dashboardCardDecoration(context),
      child: Row(
        children: [
          const _HomeScoreRing(score: null),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title ?? l10n.translate('progress_not_rated_today'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    height: 1.45,
                    color: AppColors.inkOf(context),
                  ),
                ),
                Text(
                  subtitle ?? l10n.translate('progress_empty_home_hint'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.sp,
                    height: 1.3,
                    color: AppColors.mutedOf(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _daysRatedLabel(AppLocalizations l10n, int daysRated) {
  if (daysRated <= 0) return l10n.translate('progress_today');
  if (daysRated == 1) return l10n.translate('progress_day_rated');
  return l10n
      .translate('progress_days_rated_count')
      .replaceAll('{count}', '$daysRated');
}

class _MeritRankBadge extends StatelessWidget {
  final int rank;

  const _MeritRankBadge({required this.rank});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 64.w,
      padding: EdgeInsets.symmetric(vertical: 6.h),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF24432C) : const Color(0xFFE8F1E5),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppLocalizations.of(context)!.translate('progress_class_rank'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.sp,
              height: 1.3,
              color: isDark ? const Color(0xFFCDE8D1) : const Color(0xFF23552D),
            ),
          ),
          Text(
            '$rank',
            style: TextStyle(
              fontSize: 22.sp,
              fontWeight: FontWeight.w700,
              height: 1.2,
              color: isDark ? const Color(0xFFCDE8D1) : const Color(0xFF23552D),
            ),
          ),
        ],
      ),
    );
  }
}

/// 64px ring used on the parent home progress card.
class _HomeScoreRing extends StatelessWidget {
  final num? score;

  const _HomeScoreRing({required this.score});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final size = 64.w;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _HomeScoreRingPainter(
          score: score,
          track: score == null
              ? AppColors.grey300
              : (Theme.of(context).brightness == Brightness.dark
                    ? AppColors.borderOf(context)
                    : const Color(0xFFE5ECE1)),
          fill: AppColors.primary,
          dash: Theme.of(context).brightness == Brightness.dark
              ? AppColors.mutedOf(context)
              : const Color(0xFFC5CFC0),
        ),
        child: Center(
          child: score == null
              ? Icon(
                  Icons.schedule_rounded,
                  size: 26.sp,
                  color: AppColors.mutedOf(context),
                )
              : Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      progressPercentLabel(l10n, score),
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.inkOf(context),
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _HomeScoreRingPainter extends CustomPainter {
  final num? score;
  final Color track;
  final Color fill;
  final Color dash;

  const _HomeScoreRingPainter({
    required this.score,
    required this.track,
    required this.fill,
    required this.dash,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 4;
    if (score == null) {
      _drawDashedCircle(canvas, center, radius);
      return;
    }
    final trackPaint = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);

    final value = (score!.clamp(0, 100) / 100).toDouble();
    if (value <= 0) return;
    final fillPaint = Paint()
      ..color = fill
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * value,
      false,
      fillPaint,
    );
  }

  void _drawDashedCircle(Canvas canvas, Offset center, double radius) {
    final paint = Paint()
      ..color = dash
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    final metric = path.computeMetrics().first;
    const dashLen = 5.0;
    const gap = 6.0;
    var distance = 0.0;
    while (distance < metric.length) {
      final next = math.min(distance + dashLen, metric.length);
      canvas.drawPath(metric.extractPath(distance, next), paint);
      distance += dashLen + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _HomeScoreRingPainter oldDelegate) {
    return oldDelegate.score != score ||
        oldDelegate.track != track ||
        oldDelegate.fill != fill ||
        oldDelegate.dash != dash;
  }
}

/// Criterion bars for a period.
class ProgressCriteriaList extends StatelessWidget {
  final List<ProgressCriterion> criteria;

  const ProgressCriteriaList({super.key, required this.criteria});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (criteria.isEmpty) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 6.h),
      decoration: dashboardCardDecoration(context),
      child: Column(
        children: [
          for (final criterion in criteria) ...[
            _CriterionBar(criterion: criterion, l10n: l10n),
            SizedBox(height: 10.h),
          ],
        ],
      ),
    );
  }
}

class _CriterionBar extends StatelessWidget {
  final ProgressCriterion criterion;
  final AppLocalizations l10n;

  const _CriterionBar({required this.criterion, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final max = criterion.max <= 0 ? 10 : criterion.max;
    final score = criterion.score;
    final ratio = score == null ? 0.0 : (score / max).clamp(0, 1).toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                progressCriterionLabel(l10n, criterion),
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.inkOf(context),
                ),
              ),
            ),
            Text(
              score == null
                  ? l10n.translate('progress_not_rated')
                  : '${progressScoreLabel(l10n, score)} / ${progressScoreLabel(l10n, max)}',
              style: TextStyle(
                fontSize: 12.sp,
                color: AppColors.mutedOf(context),
              ),
            ),
          ],
        ),
        SizedBox(height: 6.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(100.r),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 8.h,
            color: AppColors.primary,
            backgroundColor: AppColors.borderOf(context),
          ),
        ),
      ],
    );
  }
}

/// Simple day bars built from the API `days` list.
class ProgressDayChart extends StatelessWidget {
  final List<ProgressDayScore> days;

  const ProgressDayChart({super.key, required this.days});

  @override
  Widget build(BuildContext context) {
    if (days.isEmpty) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(12.w, 16.h, 12.w, 12.h),
      decoration: dashboardCardDecoration(context),
      child: SizedBox(
        height: 120.h,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final day in days)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 3.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: FractionallySizedBox(
                            heightFactor: day.score == null
                                ? 0.08
                                : (day.score!.clamp(0, 100) / 100)
                                      .clamp(0.08, 1)
                                      .toDouble(),
                            child: Container(
                              decoration: BoxDecoration(
                                color: day.score == null
                                    ? AppColors.borderOf(context)
                                    : AppColors.primary,
                                borderRadius: BorderRadius.circular(6.r),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        day.date.length >= 10
                            ? day.date.substring(8)
                            : day.date,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.sp,
                          color: AppColors.mutedOf(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Toppers strip used on parent, teacher, and admin screens.
class ProgressToppersList extends StatelessWidget {
  final List<ProgressTopper> toppers;

  const ProgressToppersList({super.key, required this.toppers});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (toppers.isEmpty) {
      return Text(
        l10n.translate('progress_no_toppers'),
        style: TextStyle(fontSize: 13.sp, color: AppColors.mutedOf(context)),
      );
    }
    return Container(
      decoration: dashboardCardDecoration(context),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < toppers.length; i++) ...[
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: Row(
                children: [
                  Container(
                    width: 40.w,
                    height: 40.w,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.borderDark
                          : AppColors.lightSage,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Text(
                      '${toppers[i].rank}',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          toppers[i].student.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.inkOf(context),
                          ),
                        ),
                        Text(
                          [
                            if ((toppers[i].student.className ?? '').isNotEmpty)
                              toppers[i].student.className,
                            if ((toppers[i].student.rollNo ?? '').isNotEmpty)
                              '${l10n.translate('roll')} ${toppers[i].student.rollNo}',
                          ].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: AppColors.mutedOf(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    progressPercentLabel(l10n, toppers[i].score),
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.inkOf(context),
                    ),
                  ),
                ],
              ),
            ),
            if (i != toppers.length - 1)
              Divider(height: 1, color: AppColors.borderOf(context)),
          ],
        ],
      ),
    );
  }
}

/// Teacher notes for the selected period.
class ProgressNotesList extends StatelessWidget {
  final List<ProgressNote> notes;

  const ProgressNotesList({super.key, required this.notes});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (notes.isEmpty) {
      return Text(
        l10n.translate('progress_no_notes'),
        style: TextStyle(fontSize: 13.sp, color: AppColors.mutedOf(context)),
      );
    }
    return Column(
      children: [
        for (final note in notes)
          Container(
            width: double.infinity,
            margin: EdgeInsets.only(bottom: 8.h),
            padding: EdgeInsets.all(12.w),
            decoration: dashboardCardDecoration(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  [
                    if (note.date.isNotEmpty) note.date,
                    if ((note.teacher ?? '').isNotEmpty) note.teacher,
                  ].join(' · '),
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.mutedOf(context),
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  note.note,
                  style: TextStyle(
                    fontSize: 13.sp,
                    height: 1.3,
                    color: AppColors.inkOf(context),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
