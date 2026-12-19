import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_links.dart';

/// Google Play UGC policy: lets users report abusive chat content / users.
/// The report is sent to the support mailbox for moderation.
Future<void> showReportDialog(
  BuildContext context, {
  required int reportedUserId,
  required String reportedUserName,
  String? messageText,
}) async {
  const reasons = [
    'Harassment or bullying',
    'Inappropriate or offensive content',
    'Spam',
    'Impersonation',
    'Other',
  ];
  String selected = reasons.first;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: Text(messageText == null ? 'Report user' : 'Report message'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Reporting $reportedUserName. Select a reason:'),
              RadioGroup<String>(
                groupValue: selected,
                onChanged: (v) => setState(() => selected = v ?? selected),
                child: Column(
                  children: [
                    for (final r in reasons)
                      RadioListTile<String>(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(r),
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
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Report'),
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
