import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_radius.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/dashboard_widgets.dart';
import '../../models/admin_dashboard.dart';

String _compactNumber(num value) {
  if (value == value.roundToDouble()) return value.round().toString();
  return NumberFormat('#,##0.#', 'en').format(value);
}

String _percentText(num value) => '${_compactNumber(value)}%';

class AdminAttendanceRatesCard extends StatelessWidget {
  final num? studentRate;
  final num? teacherRate;
  final String studentLabel;
  final String teacherLabel;
  final bool showStudent;
  final bool showTeacher;

  const AdminAttendanceRatesCard({
    super.key,
    required this.studentRate,
    required this.teacherRate,
    required this.studentLabel,
    required this.teacherLabel,
    this.showStudent = true,
    this.showTeacher = true,
  });

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[
      if (showStudent && studentRate != null)
        _AttendanceRing(
          rate: studentRate!,
          label: studentLabel,
          color: AppColors.primary,
          alignment: showTeacher && teacherRate != null
              ? MainAxisAlignment.start
              : MainAxisAlignment.center,
        ),
      if (showTeacher && teacherRate != null)
        _AttendanceRing(
          rate: teacherRate!,
          label: teacherLabel,
          color: AppColors.onWarningContainer,
          alignment: showStudent && studentRate != null
              ? MainAxisAlignment.end
              : MainAxisAlignment.center,
        ),
    ];
    if (items.isEmpty) return const SizedBox.shrink();

    return Container(
      decoration: dashboardCardDecoration(context),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: Container(
                  width: 1,
                  height: 44.h,
                  color: AppColors.borderOf(context),
                ),
              ),
            Expanded(child: items[i]),
          ],
        ],
      ),
    );
  }
}

class _AttendanceRing extends StatelessWidget {
  final num rate;
  final String label;
  final Color color;
  final MainAxisAlignment alignment;

  const _AttendanceRing({
    required this.rate,
    required this.label,
    required this.color,
    this.alignment = MainAxisAlignment.center,
  });

  @override
  Widget build(BuildContext context) {
    final normalized = (rate / 100).clamp(0.0, 1.0).toDouble();
    return Row(
      mainAxisAlignment: alignment,
      children: [
        SizedBox(
          width: 46.w,
          height: 46.w,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: normalized,
                strokeWidth: 4.r,
                strokeCap: StrokeCap.round,
                color: color,
                backgroundColor: AppColors.borderOf(context),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.r),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _percentText(rate),
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 9.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.inkOf(context),
                      height: 1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: 10.w),
        Flexible(
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.mutedOf(context),
              height: 1.2,
            ),
          ),
        ),
      ],
    );
  }
}

class AdminFinancialTrendChart extends StatelessWidget {
  final List<AdminFinancialTrendPoint> points;
  final String incomeLabel;
  final String expenseLabel;

  const AdminFinancialTrendChart({
    super.key,
    required this.points,
    required this.incomeLabel,
    required this.expenseLabel,
  });

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) return const SizedBox.shrink();
    var maxValue = 0.0;
    for (final point in points) {
      if (point.income > maxValue) maxValue = point.income.toDouble();
      if (point.expense > maxValue) maxValue = point.expense.toDouble();
    }
    if (maxValue <= 0) maxValue = 1;

    return Container(
      decoration: dashboardCardDecoration(context),
      padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _LegendDot(color: AppColors.primary, label: incomeLabel),
              SizedBox(width: 14.w),
              _LegendDot(color: AppColors.error, label: expenseLabel),
            ],
          ),
          SizedBox(height: 12.h),
          SizedBox(
            height: 132.h,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final point in points)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 3.w),
                      child: Column(
                        children: [
                          Expanded(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _TrendBar(
                                  value: point.income.toDouble(),
                                  maxValue: maxValue,
                                  color: AppColors.primary,
                                ),
                                SizedBox(width: 3.w),
                                _TrendBar(
                                  value: point.expense.toDouble(),
                                  maxValue: maxValue,
                                  color: AppColors.error,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 6.h),
                          Text(
                            point.month,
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
        ],
      ),
    );
  }
}

class _TrendBar extends StatelessWidget {
  final double value;
  final double maxValue;
  final Color color;

  const _TrendBar({
    required this.value,
    required this.maxValue,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final ratio = (value / maxValue).clamp(0.0, 1.0).toDouble();
        final height = value <= 0
            ? 2.h
            : (constraints.maxHeight * ratio)
                  .clamp(4.h, constraints.maxHeight)
                  .toDouble();
        return Container(
          width: 9.w,
          height: height,
          decoration: BoxDecoration(
            color: color.withValues(alpha: value <= 0 ? 0.25 : 0.9),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
        );
      },
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8.w,
          height: 8.w,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: 5.w),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w500,
            color: AppColors.mutedOf(context),
          ),
        ),
      ],
    );
  }
}

class AdminAdmissionsTrendChart extends StatelessWidget {
  final List<AdminAdmissionsTrendPoint> points;

  const AdminAdmissionsTrendChart({super.key, required this.points});

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) return const SizedBox.shrink();
    var maxCount = 0;
    for (final point in points) {
      if (point.count > maxCount) maxCount = point.count;
    }
    if (maxCount <= 0) maxCount = 1;

    return Container(
      decoration: dashboardCardDecoration(context),
      padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 10.h),
      child: SizedBox(
        height: 112.h,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final point in points)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  child: Column(
                    children: [
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final ratio = (point.count / maxCount)
                                .clamp(0.0, 1.0)
                                .toDouble();
                            final height = point.count <= 0
                                ? 2.h
                                : (constraints.maxHeight * ratio)
                                      .clamp(4.h, constraints.maxHeight)
                                      .toDouble();
                            return Align(
                              alignment: Alignment.bottomCenter,
                              child: Container(
                                width: 20.w,
                                height: height,
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(
                                    alpha: point.count <= 0 ? 0.25 : 0.9,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.sm,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        '${point.count}',
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.inkOf(context),
                        ),
                      ),
                      Text(
                        point.month,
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

class AdminClassBars extends StatelessWidget {
  final List<AdminClassSummary> classes;

  const AdminClassBars({super.key, required this.classes});

  @override
  Widget build(BuildContext context) {
    if (classes.isEmpty) return const SizedBox.shrink();
    var maxCount = 0;
    for (final item in classes) {
      if (item.studentsCount > maxCount) maxCount = item.studentsCount;
    }
    if (maxCount <= 0) maxCount = 1;

    return Container(
      decoration: dashboardCardDecoration(context),
      padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 12.h),
      child: Column(
        children: [
          for (var i = 0; i < classes.length; i++) ...[
            if (i > 0) SizedBox(height: 10.h),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        classes[i].name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.inkOf(context),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      '${classes[i].studentsCount}',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.inkOf(context),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 5.h),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: LinearProgressIndicator(
                    value: (classes[i].studentsCount / maxCount)
                        .clamp(0.0, 1.0)
                        .toDouble(),
                    minHeight: 7.h,
                    color: AppColors.primary,
                    backgroundColor: AppColors.borderOf(context),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
