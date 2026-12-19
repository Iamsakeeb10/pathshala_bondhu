import 'package:flutter/material.dart';

import '../../../shared/widgets/empty_state.dart';

/// Empty state widget for attendance screens
class EmptyAttendanceWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;

  const EmptyAttendanceWidget({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        EmptyState(icon: icon, message: title, subMessage: subtitle),
        if (action != null) action!,
      ],
    );
  }
}
