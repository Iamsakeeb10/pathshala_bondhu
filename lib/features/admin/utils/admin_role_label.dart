import '../../../shared/localization/app_localizations.dart';
import '../models/admin_session.dart';

/// Display name for the signed-in admin, accountant, or staff role.
String adminRoleLabel(AppLocalizations l10n, AdminSession session) {
  final staffRole = session.access?.role?.trim() ?? '';
  if (staffRole.isNotEmpty) return _localizedRole(l10n, staffRole);

  for (final role in session.user.roles) {
    final value = role.trim();
    if (value.isEmpty || value.startsWith('{')) continue;
    return _localizedRole(l10n, value);
  }
  return l10n.translate('role_admin');
}

String _localizedRole(AppLocalizations l10n, String role) {
  final normalized = role
      .toLowerCase()
      .replaceAll('_', ' ')
      .replaceAll('-', ' ');
  if (normalized == 'admin' || normalized == 'school admin') {
    return l10n.translate('role_admin');
  }
  if (normalized == 'accountant') {
    return l10n.translate('admin_role_accountant');
  }
  if (normalized == 'staff') {
    return l10n.translate('admin_role_staff');
  }
  final words = role
      .replaceAll('_', ' ')
      .replaceAll('-', ' ')
      .trim()
      .split(RegExp(r'\s+'));
  return words
      .map(
        (word) => word.isEmpty
            ? word
            : '${word[0].toUpperCase()}${word.substring(1)}',
      )
      .join(' ');
}

bool adminIsAccountant(AdminSession session) {
  return session.user.roles.any(
    (role) => role.toLowerCase().contains('accountant'),
  );
}
