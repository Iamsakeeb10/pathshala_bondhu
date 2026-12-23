import 'dart:async';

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
import 'package:pathshala_bondhu/shared/utils/scan_feedback_sound.dart';
import 'package:pathshala_bondhu/shared/widgets/qr_camera_scanner_screen.dart';

class _FakeSound implements ScanFeedbackSound {
  final List<String> played = [];

  @override
  Future<void> playForResult(String result) async {
    played.add(AudioScanFeedbackSound.isSuccess(result) ? 'success' : 'error');
  }

  @override
  Future<void> playError() async => played.add('error');

  @override
  Future<void> dispose() async {}
}

class _FakeTeacherQrService extends TeacherQrService {
  _FakeTeacherQrService() : super(api: AdminApiHelper(dio: Dio()));

  Object? todayError;
  Object? scanError;
  AdminScanResult result = const AdminScanResult(
    result: 'marked',
    message: 'Marked',
  );
  final List<String> scanned = [];
  int todayCalls = 0;
  Completer<TeacherQrToday>? pendingToday;

  @override
  Future<TeacherQrToday> getToday({bool mine = false}) async {
    todayCalls++;
    if (todayError != null) throw todayError!;
    final pending = pendingToday;
    if (pending != null && todayCalls > 1) return pending.future;
    return const TeacherQrToday(total: 0, scans: []);
  }

  @override
  Future<AdminScanResult> scan(String qr) async {
    scanned.add(qr);
    if (scanError != null) throw scanError!;
    return result;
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
  group('formatTeacherQrTime', () {
    test('formats scan timestamps as Bangladesh 12-hour time', () {
      expect(formatTeacherQrTime('2026-12-20T08:01:12+06:00'), '8:01 AM');
      expect(formatTeacherQrTime('2026-12-20T20:05:00+06:00'), '8:05 PM');
      expect(formatTeacherQrTime('2026-12-20T02:01:12Z'), '8:01 AM');
      expect(formatTeacherQrTime('00:30'), '12:30 AM');
      expect(formatTeacherQrTime('13:45:00'), '1:45 PM');
      expect(formatTeacherQrTime('8:05 PM'), '8:05 PM');
    });
  });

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

    final sound = _FakeSound();
    await tester.pumpWidget(
      _app(TeacherQrScreen(service: service, sound: sound)),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'S-2026-041');
    await tester.tap(find.text('Scan'));
    await tester.pumpAndSettle();

    expect(
      find.text('Your plan does not include Smart attendance.'),
      findsOneWidget,
    );
    expect(sound.played, ['error']);
  });

  testWidgets(
    'teacher QR screen keeps manual entry and offers camera scanning',
    (tester) async {
      await tester.pumpWidget(
        _app(
          TeacherQrScreen(
            service: _FakeTeacherQrService(),
            sound: _FakeSound(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Scan with camera'), findsOneWidget);

      await tester.tap(find.text('Scan with camera'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(QrCameraScannerScreen), findsOneWidget);
    },
  );

  testWidgets('teacher manual scan plays success when the student is marked', (
    tester,
  ) async {
    final service = _FakeTeacherQrService();
    final sound = _FakeSound();
    await tester.pumpWidget(
      _app(TeacherQrScreen(service: service, sound: sound)),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Xy7Kp2Qa9LmN');
    await tester.tap(find.text('Scan'));
    await tester.pumpAndSettle();

    expect(service.scanned, ['Xy7Kp2Qa9LmN']);
    expect(sound.played, ['success']);
  });

  testWidgets(
    'teacher manual scan plays error when attendance is already marked',
    (tester) async {
      final service = _FakeTeacherQrService()
        ..result = const AdminScanResult(
          result: 'already',
          message: 'Attendance already marked.',
        );
      final sound = _FakeSound();
      await tester.pumpWidget(
        _app(TeacherQrScreen(service: service, sound: sound)),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'Xy7Kp2Qa9LmN');
      await tester.tap(find.text('Scan'));
      await tester.pumpAndSettle();

      expect(sound.played, ['error']);
      expect(find.text('Attendance already marked.'), findsOneWidget);
    },
  );

  testWidgets(
    'teacher camera scan returns its result while today\'s scans are refreshing',
    (tester) async {
      final service = _FakeTeacherQrService()
        ..result = const AdminScanResult(
          result: 'marked',
          message: 'Rahim marked present.',
          studentName: 'Rahim',
        );
      final pending = Completer<TeacherQrToday>();
      service.pendingToday = pending;

      await tester.pumpWidget(
        _app(TeacherQrScreen(service: service, sound: _FakeSound())),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Scan with camera'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      final scanner = tester.widget<QrCameraScannerScreen>(
        find.byType(QrCameraScannerScreen),
      );
      var completed = false;
      final outcomeFuture = scanner.onScan('Xy7Kp2Qa9LmN').then((outcome) {
        completed = true;
        return outcome;
      });

      await tester.pump();
      await tester.pump();

      expect(service.scanned, ['Xy7Kp2Qa9LmN']);
      expect(service.todayCalls, 2);
      expect(pending.isCompleted, isFalse);
      expect(completed, isTrue);

      final outcome = await outcomeFuture;
      expect(outcome.success, isTrue);
      expect(outcome.title, 'Rahim');
      expect(outcome.message, 'Rahim marked present.');

      pending.complete(const TeacherQrToday(total: 0, scans: []));
      await tester.pumpAndSettle();
    },
  );

  testWidgets('teacher empty manual submission plays the error sound', (
    tester,
  ) async {
    final sound = _FakeSound();
    await tester.pumpWidget(
      _app(TeacherQrScreen(service: _FakeTeacherQrService(), sound: sound)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Scan'));
    await tester.pumpAndSettle();

    expect(sound.played, ['error']);
    expect(find.text('Please enter the QR code.'), findsOneWidget);
  });
}
