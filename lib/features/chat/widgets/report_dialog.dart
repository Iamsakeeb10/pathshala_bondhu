import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_links.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../shared/localization/app_localizations.dart';
import '../../../shared/localization/ui_message_localizer.dart';
import '../../../shared/utils/app_colors.dart';
import '../../../shared/widgets/app_dialog_shell.dart';

/// Google Play UGC policy: lets users report abusive chat content / users.
/// The report is sent to the support mailbox for moderation.
Future<void> showReportDialog(
  BuildContext context, {
  required int reportedUserId,
  required String reportedUserName,
  String? messageText,
}) async {
  final l10n = AppLocalizations.of(context);
  final displayName = localizeFallbackName(context, reportedUserName);
  final reasonKeys = [
    'report_harassment',
    'report_inappropriate',
    'report_spam',
    'report_impersonation',
    'report_other',
  ];
  String selected = reasonKeys.first;

  String t(String key, String fallback) => l10n?.translate(key) ?? fallback;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AppDialogShell(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: AppDialogIcon(
                icon: Icons.flag_outlined,
                color: AppColors.error,
              ),
            ),
            SizedBox(height: 16.h),
            AppDialogTitle(
              messageText == null
                  ? t('report_user', 'Report user')
                  : t('report_message', 'Report message'),
            ),
            SizedBox(height: 8.h),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppDialogMessage(
                      t(
                        'reporting_user',
                        'Reporting $displayName. Select a reason:',
                      ).replaceAll('{name}', displayName),
                      textAlign: TextAlign.start,
                    ),
                    RadioGroup<String>(
                      groupValue: selected,
                      onChanged: (v) =>
                          setState(() => selected = v ?? selected),
                      child: Column(
                        children: [
                          for (final r in reasonKeys)
                            RadioListTile<String>(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              activeColor: AppColors.primary,
                              title: Text(
                                t(r, r),
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: AppColors.inkOf(ctx),
                                ),
                              ),
                              value: r,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20.h),
            AppDialogActions(
              confirmText: t('report', 'Report'),
              cancelText: t('cancel', 'Cancel'),
              isDestructive: true,
              onCancel: () => Navigator.pop(ctx, false),
              onConfirm: () => Navigator.pop(ctx, true),
            ),
          ],
        ),
      ),
    ),
  );

  if (confirmed != true) return;

  final body = StringBuffer()
    ..writeln('Reported user: $reportedUserName (ID: $reportedUserId)')
    ..writeln('Reason: $selected');
  if (messageText != null) body.writeln('Message: "$messageText"');
  body.writeln('\nAdditional details:');

  final uri = Uri(
    scheme: 'mailto',
    path: AppLinks.supportEmail,
    queryParameters: {
      'subject': 'Pathshala Bondhu - Chat report',
      'body': body.toString(),
    },
  );
  final ok = await launchUrl(uri);
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          (l10n?.translate('report_by_email') ??
                  'Please email {email} to report.')
              .replaceAll('{email}', AppLinks.supportEmail),
        ),
      ),
    );
  }
}
