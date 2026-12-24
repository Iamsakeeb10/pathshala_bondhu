import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/students/provider/student_provider.dart';
import '../localization/app_localizations.dart';
import 'custom_appbar.dart';
import 'student_selection_bottom_sheet.dart';

/// Swap actions for a parent app bar when more than one child is linked.
List<Widget> childSwitchActions(BuildContext context) {
  if (!context.watch<StudentProvider>().hasMultipleStudents) {
    return const [];
  }
  return const [ChildSwitchAction()];
}

/// Compact child-switch control for parent headers.
///
/// Hidden when the parent has fewer than two linked children.
class ChildSwitchAction extends StatelessWidget {
  const ChildSwitchAction({super.key});

  /// Opens the child picker from a parent header.
  static const Key actionKey = ValueKey('parent_child_switch');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Consumer<StudentProvider>(
      builder: (context, provider, _) {
        if (!provider.hasMultipleStudents) {
          return const SizedBox.shrink();
        }

        return IconAction(
          key: actionKey,
          icon: Icons.swap_horiz_rounded,
          tooltip: l10n.translate('switch_child'),
          onTap: () {
            StudentSelectionBottomSheet.show(
              context,
              students: provider.students,
              onStudentSelected: provider.selectStudent,
            );
          },
        );
      },
    );
  }
}
