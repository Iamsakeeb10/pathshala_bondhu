import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_links.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/dashboard_widgets.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(title: loc.translate('privacy_policy_title')),
          Expanded(
            child: ListView(
              padding: EdgeInsets.all(16.w),
              children: [
                _buildIntroCard(context, loc),
                SizedBox(height: 16.h),
                _buildSection(
                  context,
                  Icons.info_outline_rounded,
                  loc.translate('information_collection'),
                  loc.translate('information_collection_desc'),
                ),
                SizedBox(height: 12.h),
                _buildSection(
                  context,
                  Icons.analytics_outlined,
                  loc.translate('data_usage'),
                  loc.translate('data_usage_desc'),
                ),
                SizedBox(height: 12.h),
                _buildSection(
                  context,
                  Icons.security_rounded,
                  loc.translate('data_protection'),
                  loc.translate('data_protection_desc'),
                ),
                SizedBox(height: 12.h),
                _buildSection(
                  context,
                  Icons.share_outlined,
                  loc.translate('third_party_sharing'),
                  loc.translate('third_party_sharing_desc'),
                ),
                SizedBox(height: 12.h),
                _buildSection(
                  context,
                  Icons.verified_user_rounded,
                  loc.translate('your_rights'),
                  loc.translate('your_rights_desc'),
                ),
                SizedBox(height: 12.h),
                _buildSection(
                  context,
                  Icons.edit_notifications_rounded,
                  loc.translate('policy_changes'),
                  loc.translate('policy_changes_desc'),
                ),
                SizedBox(height: 16.h),
                OutlinedButton.icon(
                  onPressed: () =>
                      _launchUrl(context, AppLinks.privacyPolicyUrl),
                  icon: const Icon(Icons.open_in_new_rounded),
                  label: Text(loc.translate('view_full_privacy')),
                ),
                SizedBox(height: 8.h),
                OutlinedButton.icon(
                  onPressed: () =>
                      _launchUrl(context, AppLinks.deleteAccountUrl),
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: Text(loc.translate('request_account_deletion')),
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
            Icons.privacy_tip_outlined,
            color: AppColors.primary,
            size: 22.sp,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loc.translate('privacy_intro'),
                  style: TextStyle(
                    fontSize: 14.sp,
                    height: 1.5,
                    color: AppColors.inkOf(context),
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  '${loc.translate('last_updated')}: 10 December 2026',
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

  Future<void> _launchUrl(BuildContext context, String url) async {
    try {
      final launched = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        _showLaunchError(context);
      }
    } catch (_) {
      if (context.mounted) _showLaunchError(context);
    }
  }

  void _showLaunchError(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context)!.translate('unable_to_open_link'),
        ),
      ),
    );
  }
}
