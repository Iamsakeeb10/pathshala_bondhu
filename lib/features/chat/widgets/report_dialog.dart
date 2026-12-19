import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_links.dart';
import '../../../shared/localization/app_localizations.dart';

/// Google Play UGC policy: lets users report abusive chat content / users.
/// The report is sent to the support mailbox for moderation.
Future<void> showReportDialog(
  BuildContext context, {
  required int reportedUserId,
  required String reportedUserName,
  String? messageText,
}) async {
  final l10n = AppLocalizations.of(context);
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
      builder: (ctx, setState) => AlertDialog(
        title: Text(
          messageText == null
              ? t('report_user', 'Report user')
              : t('report_message', 'Report message'),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t('reporting_user', 'Reporting $reportedUserName. Select a reason:')
                    .replaceAll('{name}', reportedUserName),
              ),
              RadioGroup<String>(
                groupValue: selected,
                onChanged: (v) => setState(() => selected = v ?? selected),
                child: Column(
                  children: [
                    for (final r in reasonKeys)
                      RadioListTile<String>(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          t(
                            r,
                            r,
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
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(t('cancel', 'Cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(t('report', 'Report')),
          ),
        ],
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
        content: Text('Please email ${AppLinks.supportEmail} to report.'),
      ),
    );
  }
}
