import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../core/constants/app_assets.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_radius.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';
import '../shared/widgets/app_action_card.dart';
import '../shared/widgets/app_card.dart';
import '../shared/widgets/app_hexagon_avatar.dart';
import '../shared/widgets/app_menu_item.dart';
import '../shared/widgets/employee_app_bar.dart';

/// "More" tab: profile card, quick actions and account menu.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key, required this.onSignOut});

  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: EmployeeAppBar(
        title: 'More',
        backgroundColor: AppColors.background,
        showBottomDivider: false,
      ),
      body: ListView(
        padding: EdgeInsets.all(AppSpacing.md),
        children: [
          AppCard(
            borderRadius: AppRadius.md,
            padding: EdgeInsets.all(AppSpacing.md),
            onTap: () => _showProfileSheet(context),
            child: Row(
              children: [
                AppHexagonAvatar(width: 56.w),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ayesha Rahman',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.subtitleSmSemiBold.copyWith(
                          color: AppColors.headingInk,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'Product Designer · MONICO',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.captionLg.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, size: 22.w, color: AppColors.ink9),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.lg),
          Text(
            'Manage Organization',
            style: AppTypography.subtitleSmSemiBold.copyWith(
              color: AppColors.headingInk,
            ),
          ),
          SizedBox(height: AppSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppActionCard(
                  asset: AppAssets.createUser,
                  label: 'Add Employee',
                  onTap: () {},
                ),
              ),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppActionCard(
                  asset: AppAssets.report,
                  label: 'Reports',
                  onTap: () {},
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.lg),
          AppCard(
            borderRadius: AppRadius.md,
            padding: EdgeInsets.symmetric(vertical: AppSpacing.xxs),
            child: Column(
              children: [
                AppMenuItem(
                  asset: AppAssets.settings,
                  label: 'Settings',
                  showChevron: true,
                  onTap: () {},
                ),
                AppMenuItem(
                  asset: AppAssets.helpAndSupport,
                  label: 'Help & Support',
                  showChevron: true,
                  onTap: () {},
                ),
                AppMenuItem(
                  asset: AppAssets.logOut,
                  label: 'Log out',
                  isDestructive: true,
                  showDivider: false,
                  onTap: onSignOut,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showProfileSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.lg),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppHexagonAvatar(width: 72.w, showBorder: false),
                SizedBox(height: AppSpacing.md),
                Text(
                  'Ayesha Rahman',
                  style: AppTypography.subtitleSmSemiBold.copyWith(
                    color: AppColors.headingInk,
                  ),
                ),
                SizedBox(height: AppSpacing.xxs),
                Text(
                  'Product Designer · MONICO Technologies',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyLg.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: AppSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
