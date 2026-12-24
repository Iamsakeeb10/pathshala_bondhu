import '../../../app/constants/user_role.dart';
import '../../../shared/localization/app_localizations.dart';

class LoginValidators {
  LoginValidators._();

  static String? phone(String? value, AppLocalizations l10n) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return l10n.translate('phone_required');
    }
    final normalized = trimmed.replaceAll(RegExp(r'[\s\-()]'), '');
    if (!RegExp(r'^\+?[0-9০-৯]+$').hasMatch(normalized)) {
      return l10n.translate('phone_invalid');
    }
    final digits = RegExp(r'[0-9০-৯]').allMatches(normalized).length;
    if (digits < 6 || digits > 15) {
      return l10n.translate('phone_invalid');
    }
    return null;
  }

  static String? email(String? value, AppLocalizations l10n) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return l10n.translate('email_required');
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(trimmed)) {
      return l10n.translate('email_invalid');
    }
    return null;
  }

  static String? password(String? value, UserRole role, AppLocalizations l10n) {
    if (value == null || value.isEmpty) {
      return l10n.translate('password_required');
    }
    if (role == UserRole.admin) return null;

    if (value.length < 8) {
      return l10n.translate('password_min');
    }
    if (value.length > 10) {
      return l10n.translate('password_max');
    }
    return null;
  }
}
