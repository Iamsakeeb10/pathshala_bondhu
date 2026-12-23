import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../utils/app_colors.dart';

/// Circular primary create action used on list screens.
///
/// [heroTag] is null so screens that stay mounted together in an
/// [IndexedStack] do not collide on the default FAB hero.
class AppCircularFab extends StatelessWidget {
  final String tooltip;
  final VoidCallback onPressed;
  final IconData icon;

  const AppCircularFab({
    super.key,
    required this.tooltip,
    required this.onPressed,
    this.icon = Icons.add_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      heroTag: null,
      tooltip: tooltip,
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.onPrimary,
      shape: const CircleBorder(),
      onPressed: onPressed,
      child: Icon(icon, size: 26.sp),
    );
  }
}
