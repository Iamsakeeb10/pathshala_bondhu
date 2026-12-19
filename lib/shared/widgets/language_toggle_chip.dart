import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../app/providers/language_provider.dart';
import '../localization/app_localizations.dart';
import '../utils/app_colors.dart';

/// Compact Bangla / English switch for onboarding.
class LanguageToggleChip extends StatelessWidget {
  const LanguageToggleChip({super.key});

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LanguageProvider>();
    final l10n = AppLocalizations.of(context)!;
    final code = language.currentLocale.languageCode;

    return Container(
      padding: EdgeInsets.all(3.r),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Segment(
            label: l10n.translate('language_bangla'),
            selected: code == 'bn',
            onTap: () => language.changeLanguage(const Locale('bn')),
          ),
          SizedBox(width: 2.w),
          _Segment(
            label: l10n.translate('language_english'),
            selected: code == 'en',
            onTap: () => language.changeLanguage(const Locale('en')),
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: selected ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        constraints: BoxConstraints(minWidth: 60.w, minHeight: 32.h),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.lightSage : Colors.transparent,
          borderRadius: BorderRadius.circular(7.r),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected
                ? AppColors.forestGreen
                : AppColors.mutedOf(context),
          ),
        ),
      ),
    );
  }
}
