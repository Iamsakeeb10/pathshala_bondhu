import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../app/router/app_router.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/language_toggle_chip.dart';

/// First-launch onboarding. Shown only once.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const String _hasSeenOnboardingKey = 'has_seen_onboarding';

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hasSeenOnboardingKey, true);
    if (!mounted) return;
    context.go(AppRouter.login);
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            children: [
              const Align(
                alignment: Alignment.centerRight,
                child: LanguageToggleChip(),
              ),
              const Spacer(),
              Image.asset(
                'assets/images/main_logo.png',
                width: 120.w,
                height: 120.w,
              ),
              Text(
                localizations.translate('welcome_to_pathshala_bondhu'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.inkOf(context),
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                localizations.translate('your_school_companion'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.primary,
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                localizations.translate('welcome_description'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15.sp,
                  height: 1.5,
                  color: AppColors.mutedOf(context),
                ),
              ),
              SizedBox(height: 24.h),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8.w,
                runSpacing: 8.h,
                children: [
                  _chip(localizations.translate('attendance')),
                  _chip(localizations.translate('fees')),
                  _chip(localizations.translate('result')),
                  _chip(localizations.translate('diary')),
                ],
              ),
              const Spacer(),
              CustomButton(
                text: localizations.translate('get_started'),
                onPressed: _completeOnboarding,
              ),
              SizedBox(height: 12.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String label) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors.lightSage,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13.sp,
          fontWeight: FontWeight.w600,
          color: AppColors.forestGreen,
        ),
      ),
    );
  }
}
