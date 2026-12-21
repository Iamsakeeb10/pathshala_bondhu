import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/theme/providers/auth_provider.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/widgets/app_bottom_nav.dart';
import '../../../diary/presentation/screens/teacher_diary_list_screen.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../notifications/screens/notification_screen.dart';
import '../../../profile/presentation/pages/profile_screen.dart';
import '../../../students/ui/students_screen.dart';
import '../../../teacher_attendance/ui/teacher_class_tab.dart';

/// Dashboard shell with role-based bottom navigation.
///
/// Parent: Home | Children | Notices | Profile
/// Teacher: Home | Class | Diary | Profile
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final l10n = AppLocalizations.of(context)!;
    final pages = _pages(authProvider);
    final items = _items(authProvider, l10n);

    final clampedIndex = _currentIndex.clamp(0, pages.length - 1);
    if (clampedIndex != _currentIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _currentIndex = 0);
      });
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: IndexedStack(index: clampedIndex, children: pages),
      bottomNavigationBar: AppBottomNav(
        selectedIndex: clampedIndex,
        onSelected: (index) => setState(() => _currentIndex = index),
        items: items,
      ),
    );
  }

  List<Widget> _pages(AuthProvider authProvider) {
    if (authProvider.isTeacher) {
      return const [
        HomeScreen(),
        TeacherClassTab(),
        TeacherDiaryListScreen(asTab: true),
        ProfileScreen(),
      ];
    }

    return const [
      HomeScreen(),
      StudentsScreen(),
      NotificationScreen(asTab: true),
      ProfileScreen(),
    ];
  }

  List<AppBottomNavItem> _items(
    AuthProvider authProvider,
    AppLocalizations l10n,
  ) {
    if (authProvider.isTeacher) {
      return [
        AppBottomNavItem(
          icon: Icons.home_outlined,
          label: l10n.translate('home'),
        ),
        AppBottomNavItem(
          icon: Icons.menu_book_outlined,
          label: l10n.translate('class_tab'),
        ),
        AppBottomNavItem(
          icon: Icons.edit_note_outlined,
          label: l10n.translate('diary'),
        ),
        AppBottomNavItem(
          icon: Icons.person_outline,
          label: l10n.translate('profile'),
        ),
      ];
    }

    return [
      AppBottomNavItem(
        icon: Icons.home_outlined,
        label: l10n.translate('home'),
      ),
      AppBottomNavItem(
        icon: Icons.child_care_outlined,
        label: l10n.translate('my_children'),
      ),
      AppBottomNavItem(
        icon: Icons.notifications_outlined,
        label: l10n.translate('notices'),
      ),
      AppBottomNavItem(
        icon: Icons.person_outline,
        label: l10n.translate('profile'),
      ),
    ];
  }
}
