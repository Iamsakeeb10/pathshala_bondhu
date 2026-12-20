import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/main.dart';
import 'package:pathshala_bondhu/shared/localization/app_localizations.dart';

void main() {
  test('localizations include admin strings in English and Bangla', () {
    final english = AppLocalizations(const Locale('en'));
    final bangla = AppLocalizations(const Locale('bn'));

    expect(english.translate('admin'), 'Admin');
    expect(english.translate('role_admin'), 'Admin');
    expect(english.translate('admin_login'), 'Admin Login');
    expect(
      english.translate('admin_permission_denied'),
      'You do not have permission to do this.',
    );
    expect(english.translate('admin_session_unavailable'), contains('session'));
    expect(bangla.translate('admin'), 'অ্যাডমিন');
    expect(bangla.translate('role_admin'), 'অ্যাডমিন');
    expect(bangla.translate('admin_panel'), 'অ্যাডমিন প্যানেল');
  });

  test('MyApp type remains available', () {
    expect(const MyApp(), isA<MyApp>());
  });
}
