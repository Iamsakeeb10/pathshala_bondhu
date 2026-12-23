import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../localization/app_localizations.dart';

Future<bool> launchPhoneDialer(String rawPhone) async {
  final phone = rawPhone.trim();
  if (phone.isEmpty) return false;
  try {
    return await launchUrl(
      Uri(scheme: 'tel', path: phone),
      mode: LaunchMode.externalApplication,
    );
  } catch (_) {
    return false;
  }
}

Future<void> openPhoneDialer(BuildContext context, String rawPhone) async {
  final launched = await launchPhoneDialer(rawPhone);
  if (!launched && context.mounted) {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            l10n?.translate('call_failed') ??
                'Could not open the phone dialer.',
          ),
        ),
      );
  }
}
