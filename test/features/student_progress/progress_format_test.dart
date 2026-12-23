import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/shared/localization/app_localizations.dart';
import 'package:pathshala_bondhu/features/student_progress/utils/progress_format.dart';

void main() {
  testWidgets('overall scores use a percent sign and criteria stay numeric', (
    tester,
  ) async {
    late AppLocalizations l10n;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        home: Builder(
          builder: (context) {
            l10n = AppLocalizations.of(context)!;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    await tester.pump();

    expect(progressPercentLabel(l10n, 80), '80%');
    expect(progressPercentLabel(l10n, 87.5), '87.5%');
    expect(progressPercentLabel(l10n, null), 'Not rated');
    expect(progressScoreLabel(l10n, 8), '8');
  });
}
