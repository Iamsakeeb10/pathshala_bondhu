import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/app/theme/app_theme.dart';
import 'package:pathshala_bondhu/core/network/api_exception.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_api_helper.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_v1_models.dart';
import 'package:pathshala_bondhu/features/teacher_attendance/data/teacher_qr_service.dart';
import 'package:pathshala_bondhu/features/teacher_attendance/screens/teacher_qr_screen.dart';
import 'package:pathshala_bondhu/shared/localization/app_localizations.dart';

class _FakeTeacherQrService extends TeacherQrService {
  _FakeTeacherQrService() : super(api: AdminApiHelper(dio: Dio()));

  Object? todayError;
  Object? scanError;

  @override
  Future<TeacherQrToday> getToday({bool mine = false}) async {
    if (todayError != null) throw todayError!;
    return const TeacherQrToday(total: 0, scans: []);
  }

  @override
  Future<AdminScanResult> scan(String qr) async {
    if (scanError != null) throw scanError!;
    return const AdminScanResult(result: 'marked', message: 'Marked');
  }
}

Widget _app(Widget home) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (context, child) => MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      theme: AppTheme.lightTheme(const Locale('en')),
      home: home,
    ),
  );
}

void main() {
  testWidgets('teacher QR screen shows the server message on 403', (
    tester,
  ) async {
    final service = _FakeTeacherQrService()
      ..todayError = const ApiException(
        kind: ApiErrorKind.forbidden,
        message: 'Your plan does not include Smart attendance.',
      );

    await tester.pumpWidget(_app(TeacherQrScreen(service: service)));
    await tester.pumpAndSettle();

    expect(
      find.text('Your plan does not include Smart attendance.'),
      findsOneWidget,
    );
  });

  testWidgets('teacher QR scan shows the server message on 403', (
    tester,
  ) async {
    final service = _FakeTeacherQrService()
      ..scanError = const ApiException(
        kind: ApiErrorKind.forbidden,
        message: 'Your plan does not include Smart attendance.',
      );

    await tester.pumpWidget(_app(TeacherQrScreen(service: service)));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'S-2026-041');
    await tester.tap(find.text('Scan'));
    await tester.pumpAndSettle();

    expect(
      find.text('Your plan does not include Smart attendance.'),
      findsOneWidget,
    );
  });
}
