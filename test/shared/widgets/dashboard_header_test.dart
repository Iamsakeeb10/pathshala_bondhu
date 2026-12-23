import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/shared/widgets/dashboard_header.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpHeader(
    WidgetTester tester, {
    required Size size,
    String subtitle = 'হাফেজা ইউসুফ ক্যাডেট মাদ্রাসা',
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) => MaterialApp(
          home: Scaffold(
            body: DashboardHeader(
              greeting: 'Good evening',
              dateLabel: 'Wed, Dec 23',
              name: 'Rashed Islam',
              subtitle: subtitle,
              leadingSpacer: 52,
              actions: const [Icon(Icons.notifications_outlined)],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('home header fits greeting lines on a short phone', (
    tester,
  ) async {
    await pumpHeader(tester, size: const Size(720, 1280));
    expect(tester.takeException(), isNull);
    expect(find.text('Rashed Islam'), findsOneWidget);
    expect(find.text('হাফেজা ইউসুফ ক্যাডেট মাদ্রাসা'), findsOneWidget);
  });

  testWidgets('home header fits greeting lines on the design size', (
    tester,
  ) async {
    await pumpHeader(tester, size: const Size(750, 1624));
    expect(tester.takeException(), isNull);
  });
}
