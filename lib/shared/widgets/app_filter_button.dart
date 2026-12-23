import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../utils/app_colors.dart';
import 'custom_appbar.dart';

/// AppBar filter action with a primary dot when filters are active.
class AppFilterButton extends StatelessWidget {
  final VoidCallback onTap;
  final String tooltip;
  final bool active;

  const AppFilterButton({
    super.key,
    required this.onTap,
    required this.tooltip,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    final button = AppBarCircleButton(
      icon: Icons.tune_rounded,
      tooltip: tooltip,
      onTap: onTap,
    );
    if (!active) return button;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        button,
        Positioned(
          right: 3.w,
          top: 3.w,
          child: Container(
            width: 9.w,
            height: 9.w,
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
              border: Border.all(
                color: Theme.of(context).scaffoldBackgroundColor,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
