import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../shared/localization/app_localizations.dart';
import '../../../shared/utils/app_colors.dart';
import '../../../shared/widgets/custom_appbar.dart';

/// Date selector widget for attendance screens
class DateSelectorWidget extends StatelessWidget {
  final DateTime selectedDate;
  final VoidCallback onPreviousDay;
  final VoidCallback onNextDay;
  final VoidCallback onDateTap;
  final bool canGoForward;

  const DateSelectorWidget({
    super.key,
    required this.selectedDate,
    required this.onPreviousDay,
    required this.onNextDay,
    required this.onDateTap,
    this.canGoForward = true,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isToday = DateUtils.isSameDay(selectedDate, DateTime.now());
    final locale = Localizations.localeOf(context).toString();
    String formattedDate;
    try {
      formattedDate = DateFormat.yMMMMd(locale).format(selectedDate);
    } catch (_) {
      formattedDate = DateFormat('dd MMMM yyyy').format(selectedDate);
    }

    return Row(
      children: [
        AppBarCircleButton(
          icon: Icons.chevron_left_rounded,
          onTap: onPreviousDay,
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: InkWell(
            onTap: onDateTap,
            borderRadius: BorderRadius.circular(12.r),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: Column(
                children: [
                  Text(
                    formattedDate,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.inkOf(context),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  if (isToday)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.borderDark
                            : AppColors.secondaryContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        localizations.translate('today'),
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: isDark
                              ? AppColors.warmWhite
                              : AppColors.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  else
                    Text(
                      _getDayOfWeek(selectedDate, localizations),
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppColors.mutedOf(context),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(width: 12.w),
        Opacity(
          opacity: canGoForward ? 1 : 0.4,
          child: AppBarCircleButton(
            icon: Icons.chevron_right_rounded,
            onTap: canGoForward ? onNextDay : () {},
          ),
        ),
      ],
    );
  }

  String _getDayOfWeek(DateTime date, AppLocalizations localizations) {
    final days = [
      localizations.translate('monday'),
      localizations.translate('tuesday'),
      localizations.translate('wednesday'),
      localizations.translate('thursday'),
      localizations.translate('friday'),
      localizations.translate('saturday'),
      localizations.translate('sunday'),
    ];

    return days[date.weekday - 1];
  }
}
