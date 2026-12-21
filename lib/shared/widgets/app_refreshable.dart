import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

/// Pull-to-refresh wrapper that keeps empty and error states refreshable.
class AppRefreshable extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final Widget child;

  const AppRefreshable({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (child is ScrollView) {
      return RefreshIndicator(
        color: AppColors.primary,
        onRefresh: onRefresh,
        child: child,
      );
    }
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: onRefresh,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: child,
            ),
          );
        },
      ),
    );
  }
}
