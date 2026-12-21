import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../core/providers/notification_permission_provider.dart';
import '../localization/app_localizations.dart';
import '../utils/app_colors.dart';

/// Small banner shown when Android notifications are blocked or disabled.
class NotificationPermissionBanner extends StatelessWidget {
  const NotificationPermissionBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final NotificationPermissionProvider provider;
    try {
      provider = Provider.of<NotificationPermissionProvider>(context);
    } on ProviderNotFoundException {
      return const SizedBox.shrink();
    }

    if (!provider.shouldShowSettingsBanner) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context)!;
    final foreground = AppColors.onWarningContainerOf(context);

    return Material(
      color: AppColors.warningContainerOf(context),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 6.h, 8.w, 6.h),
        child: Row(
          children: [
            Icon(
              Icons.notifications_off_outlined,
              size: 18.sp,
              color: foreground,
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                l10n.translate('notifications_blocked_banner'),
                style: TextStyle(fontSize: 12.sp, color: foreground),
              ),
            ),
            TextButton(
              onPressed: provider.isRequestingPermission
                  ? null
                  : () => provider.openSettings(),
              style: TextButton.styleFrom(
                foregroundColor: foreground,
                padding: EdgeInsets.symmetric(horizontal: 8.w),
                minimumSize: Size(0, 32.h),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                l10n.translate('open_settings'),
                style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
