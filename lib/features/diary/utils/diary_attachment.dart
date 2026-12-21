import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/constants/api_constants.dart';
import '../../../shared/localization/app_localizations.dart';

String resolveDiaryAttachmentUrl(String rawUrl) {
  final value = rawUrl.trim();
  if (value.isEmpty) return '';
  if (value.startsWith('http://') || value.startsWith('https://')) {
    return value.replaceFirst(
      'http://pathshalabondhu.top',
      'https://pathshalabondhu.top',
    );
  }
  final origin = ApiConstants.baseUrl.replaceAll('/api/v1', '');
  if (value.startsWith('/')) return '$origin$value';
  if (value.startsWith('storage/')) return '$origin/$value';
  return '$origin/storage/$value';
}

Future<void> openDiaryAttachment(BuildContext context, String? rawUrl) async {
  final l10n = AppLocalizations.of(context)!;
  final resolved = resolveDiaryAttachmentUrl(rawUrl ?? '');
  var opened = false;
  if (resolved.isNotEmpty) {
    try {
      opened = await launchUrl(
        Uri.parse(resolved),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      opened = false;
    }
  }
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(l10n.translate('unable_to_open_attachment'))),
      );
  }
}
