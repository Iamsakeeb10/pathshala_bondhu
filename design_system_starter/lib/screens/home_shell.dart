import 'package:flutter/material.dart';

import '../core/constants/app_assets.dart';
import '../shared/widgets/app_bottom_nav_bar.dart';
import 'dashboard_screen.dart';
import 'more_screen.dart';
import 'placeholder_screen.dart';
import 'report_screen.dart';
import 'sign_in_screen.dart';

/// Bottom-navigation shell with the app's five primary destinations.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  void _signOut() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const SignInScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const DashboardScreen(),
      const ReportScreen(),
      const PlaceholderScreen(
        title: 'Employees',
        message: 'Directory, profiles and enrollments live here.',
        asset: AppAssets.employee,
      ),
      const PlaceholderScreen(
        title: 'Pendings',
        message: 'Approvals waiting for your action appear here.',
        asset: AppAssets.pending,
      ),
      MoreScreen(onSignOut: _signOut),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          AppBottomNavItem(assetPath: AppAssets.dashboard, label: 'Dashboard'),
          AppBottomNavItem(assetPath: AppAssets.report, label: 'Report'),
          AppBottomNavItem(assetPath: AppAssets.employee, label: 'Employees'),
          AppBottomNavItem(assetPath: AppAssets.pending, label: 'Pendings'),
          AppBottomNavItem(assetPath: AppAssets.menu, label: 'More'),
        ],
      ),
    );
  }
}
