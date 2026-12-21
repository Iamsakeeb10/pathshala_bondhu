import 'package:flutter/material.dart';

/// Lets admin tab headers open the drawer owned by the admin shell.
class AdminDrawerScope extends InheritedWidget {
  final VoidCallback openDrawer;

  const AdminDrawerScope({
    super.key,
    required this.openDrawer,
    required super.child,
  });

  static AdminDrawerScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AdminDrawerScope>();
  }

  @override
  bool updateShouldNotify(AdminDrawerScope oldWidget) {
    return openDrawer != oldWidget.openDrawer;
  }
}
