import 'package:flutter/material.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import 'admin_drawer_scope.dart';

/// Hamburger button that opens the admin navigation drawer.
///
/// Renders nothing when the surrounding screen is outside the admin shell.
class AdminMenuButton extends StatelessWidget {
  const AdminMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AdminDrawerScope.maybeOf(context);
    if (scope == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    return AppBarCircleButton(
      icon: Icons.menu_rounded,
      tooltip: l10n.translate('admin_open_menu'),
      onTap: scope.openDrawer,
    );
  }
}
