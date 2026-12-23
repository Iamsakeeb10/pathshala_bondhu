import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../shared/localization/app_localizations.dart';
import '../../../shared/utils/app_colors.dart';
import '../models/progress_models.dart';

/// `YYYY-MM-DD` for progress API queries.
String progressDateParam(DateTime date) {
  return DateFormat('yyyy-MM-dd').format(date);
}

/// Criterion mark text, or the localized unrated label.
String progressScoreLabel(AppLocalizations l10n, num? score) {
  if (score == null) return l10n.translate('progress_not_rated');
  if (score == score.roundToDouble()) return score.round().toString();
  return score.toStringAsFixed(1);
}

/// Overall 0–100 score as a percent, or the localized unrated label.
String progressPercentLabel(AppLocalizations l10n, num? score) {
  if (score == null) return l10n.translate('progress_not_rated');
  return '${progressScoreLabel(l10n, score)}%';
}

/// Localized criterion name, falling back to the API label.
String progressCriterionLabel(
  AppLocalizations l10n,
  ProgressCriterion criterion,
) {
  switch (criterion.key) {
    case 'homework':
      return l10n.translate('homework');
    case 'discipline':
      return l10n.translate('progress_discipline');
    case 'attention':
      return l10n.translate('progress_attention');
    case 'behaviour':
    case 'behavior':
      return l10n.translate('progress_behaviour');
    case 'cleanliness':
      return l10n.translate('progress_cleanliness');
    default:
      return criterion.label.isNotEmpty ? criterion.label : criterion.key;
  }
}

/// Preview score from rated criteria. Unrated criteria are ignored.
num? previewProgressScore(
  Map<String, num> scores,
  List<ProgressCriterion> criteria,
) {
  if (scores.isEmpty) return null;
  num total = 0;
  num maxTotal = 0;
  for (final criterion in criteria) {
    final value = scores[criterion.key];
    if (value == null) continue;
    total += value;
    maxTotal += criterion.max;
  }
  if (maxTotal <= 0) return null;
  return (total / maxTotal) * 100;
}

DateTime progressToday() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

Future<DateTime?> pickProgressDate(
  BuildContext context, {
  required DateTime initial,
}) {
  final today = progressToday();
  final clamped = initial.isAfter(today) ? today : initial;
  return showDatePicker(
    context: context,
    initialDate: clamped,
    firstDate: DateTime(today.year - 2),
    lastDate: today,
    builder: (context, child) {
      return Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(
            context,
          ).colorScheme.copyWith(primary: AppColors.primary),
        ),
        child: child ?? const SizedBox.shrink(),
      );
    },
  );
}
