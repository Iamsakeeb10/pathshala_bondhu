import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:brickbox_ui_starter/app.dart';

void main() {
  testWidgets('sign-in screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(const StarterApp());
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('dashboard and bottom tabs render', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1125, 2436);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const StarterApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Attendance Feed'), findsOneWidget);

    await tester.tap(find.text('Report'));
    await tester.pumpAndSettle();
    expect(find.text('Attendance Report'), findsOneWidget);

    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.text('Manage Organization'), findsOneWidget);
  });
}
