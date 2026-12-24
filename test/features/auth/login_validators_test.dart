import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/app/constants/user_role.dart';
import 'package:pathshala_bondhu/features/auth/utils/login_validators.dart';
import 'package:pathshala_bondhu/shared/localization/app_localizations.dart';

void main() {
  final l10n = AppLocalizations(const Locale('en'));

  group('LoginValidators.password', () {
    test('rejects an empty password for every role', () {
      for (final role in UserRole.values) {
        expect(
          LoginValidators.password('', role, l10n),
          'Password is required',
        );
      }
    });

    test('keeps the 8 to 10 character rule for parents and teachers', () {
      for (final role in [UserRole.parent, UserRole.teacher]) {
        expect(LoginValidators.password('1234567', role, l10n), isNotNull);
        expect(LoginValidators.password('12345678', role, l10n), isNull);
        expect(LoginValidators.password('1234567890', role, l10n), isNull);
        expect(LoginValidators.password('12345678901', role, l10n), isNotNull);
      }
    });

    test('accepts admin passwords outside the old length window', () {
      expect(LoginValidators.password('secret', UserRole.admin, l10n), isNull);
      expect(
        LoginValidators.password(
          'a-very-long-admin-passphrase',
          UserRole.admin,
          l10n,
        ),
        isNull,
      );
    });
  });

  test('phone validation accepts local, international, and Bangla digits', () {
    expect(LoginValidators.phone('', l10n), 'Phone number is required');
    expect(LoginValidators.phone('   ', l10n), 'Phone number is required');
    expect(LoginValidators.phone('123', l10n), 'Enter a valid phone number');
    expect(
      LoginValidators.phone('not-a-phone', l10n),
      'Enter a valid phone number',
    );
    expect(LoginValidators.phone('01711000000', l10n), isNull);
    expect(LoginValidators.phone('+880 1711-000000', l10n), isNull);
    expect(LoginValidators.phone('০১৭১১০০০০০০', l10n), isNull);
  });

  test('email validation remains role appropriate', () {
    expect(LoginValidators.email('', l10n), isNotNull);
    expect(LoginValidators.email('admin@school.com', l10n), isNull);
    expect(LoginValidators.email('not-an-email', l10n), isNotNull);
  });
}
