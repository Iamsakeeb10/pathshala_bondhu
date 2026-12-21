import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/shared/utils/app_colors.dart';
import 'package:pathshala_bondhu/shared/widgets/animated_dialog.dart';
import 'package:pathshala_bondhu/shared/widgets/app_dialog_shell.dart';
import 'package:pathshala_bondhu/shared/widgets/modern_alert.dart';

Widget _host(void Function(BuildContext context) onOpen) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    minTextAdapt: true,
    splitScreenMode: true,
    builder: (context, child) => MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => onOpen(context),
            child: const Text('Open'),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('destructive confirmation uses the shared dialog and red icon', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _host((context) {
        AnimatedDialog.show<bool>(
          context: context,
          title: 'Logout',
          message: 'Are you sure you want to logout?',
          icon: Icons.logout_rounded,
          isDestructive: true,
          confirmText: 'Logout',
          cancelText: 'Cancel',
        );
      }),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.byType(AppDialogShell), findsOneWidget);
    final dialog = tester.widget<Dialog>(find.byType(Dialog));
    expect(dialog.insetPadding, AppDialogShell.insetPadding());

    final icon = tester.widget<Icon>(find.byIcon(Icons.logout_rounded));
    expect(icon.color, AppColors.error);

    final width = tester.getSize(find.byType(AppDialogShell)).width;
    expect(width, greaterThan(300));
  });

  testWidgets('alert uses the shared dialog frame', (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _host((context) {
        ModernAlert.show(
          context: context,
          type: AlertType.error,
          title: 'Login failed',
          message: 'Invalid credentials.',
          confirmText: 'OK',
        );
      }),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.byType(AppDialogShell), findsOneWidget);
    expect(find.text('Login failed'), findsOneWidget);
    final dialog = tester.widget<Dialog>(find.byType(Dialog));
    expect(dialog.insetPadding, AppDialogShell.insetPadding());
    final icon = tester.widget<Icon>(find.byIcon(Icons.error_outline_rounded));
    expect(icon.color, AppColors.error);
  });
}
