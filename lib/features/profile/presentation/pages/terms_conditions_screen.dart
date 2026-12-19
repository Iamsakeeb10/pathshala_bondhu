import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_features.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/dashboard_widgets.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(title: loc.translate('terms_conditions_title')),
          Expanded(
            child: ListView(
              padding: EdgeInsets.all(16.w),
              children: [
                _buildIntroCard(context, loc),
                SizedBox(height: 16.h),
                _buildSection(
                  context,
                  Icons.check_circle_outline_rounded,
                  loc.translate('acceptance_terms'),
                  loc.translate('acceptance_terms_desc'),
                ),
                SizedBox(height: 12.h),
                _buildSection(
                  context,
                  Icons.person_outline_rounded,
                  loc.translate('user_responsibilities'),
                  loc.translate('user_responsibilities_desc'),
                ),
                SizedBox(height: 12.h),
                _buildSection(
                  context,
                  Icons.school_outlined,
                  loc.translate('service_description'),
                  loc.translate('service_description_desc'),
                ),
                SizedBox(height: 12.h),
                _buildSection(
                  context,
                  Icons.copyright_rounded,
                  loc.translate('intellectual_property'),
                  loc.translate('intellectual_property_desc'),
                ),
                SizedBox(height: 12.h),
                _buildSection(
                  context,
                  Icons.warning_amber_rounded,
                  loc.translate('limitation_liability'),
                  loc.translate('limitation_liability_desc'),
                ),
                SizedBox(height: 12.h),
                _buildSection(
                  context,
                  Icons.block_rounded,
                  loc.translate('termination'),
                  loc.translate('termination_desc'),
                ),
                SizedBox(height: 12.h),
                _buildSection(
                  context,
                  Icons.gavel_rounded,
                  loc.translate('governing_law'),
                  loc.translate('governing_law_desc'),
                ),
                if (AppFeatures.chatEnabled) ...[
                  SizedBox(height: 12.h),
                  _buildSection(
                    context,
                    Icons.flag_rounded,
                    loc.translate('chat_conduct'),
                    loc.translate('chat_conduct_desc'),
                  ),
                ],
                SizedBox(height: 12.h),
                _buildSection(
                  context,
                  Icons.contact_support_rounded,
                  loc.translate('contact_for_terms'),
                  loc.translate('contact_for_terms_desc'),
                ),
                SizedBox(height: 24.h),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIntroCard(BuildContext context, AppLocalizations loc) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: dashboardCardDecoration(context),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: AppColors.primary,
            size: 22.sp,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loc.translate('terms_intro'),
                  style: TextStyle(
                    fontSize: 14.sp,
                    height: 1.5,
                    color: AppColors.inkOf(context),
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  '${loc.translate('last_updated')}: 25 January 2026',
                  style: TextStyle(
                    fontSize: 12.sp,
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

  Widget _buildSection(
    BuildContext context,
    IconData icon,
    String title,
    String description,
  ) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: dashboardCardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(icon, color: AppColors.primary, size: 20.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkOf(context),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            description,
            style: TextStyle(
              fontSize: 14.sp,
              height: 1.6,
              color: AppColors.mutedOf(context),
            ),
          ),
        ],
      ),
    );
  }
}
