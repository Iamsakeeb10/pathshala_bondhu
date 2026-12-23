import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/app/theme/app_theme.dart';
import 'package:pathshala_bondhu/core/network/api_exception.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_v1_service.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_session.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_v1_models.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_qr_screen.dart';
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

class _FakeAdminService extends AdminV1Service {
  _FakeAdminService() : super(dio: Dio());

  AdminScanResult result = const AdminScanResult(
    result: 'marked',
    message: 'Rahim marked present.',
    studentName: 'Rahim',
  );
  Object? scanError;
  final List<String> scanned = [];
  int cardCalls = 0;
  Completer<List<AdminQrCard>>? pendingCards;

  @override
  Future<AdminScanResult> scan(String qr) async {
    scanned.add(qr);
    if (scanError != null) throw scanError!;
    return result;
  }

  @override
  Future<List<AdminClassBatch>> getClassBatches() async => const [
    AdminClassBatch(id: '1', name: 'Class 1'),
  ];

  @override
  Future<List<AdminQrCard>> getQrCards({String? classId}) async {
    cardCalls++;
    final pending = pendingCards;
    if (pending != null && cardCalls > 1) return pending.future;
    return const [];
  }
}

const _session = AdminSession(
  user: AdminUser(id: '1', name: 'Manager', roles: ['school-admin']),
  school: AdminSchool(id: '1', name: 'Demo School', isActive: true),
  features: {'smart_attendance'},
);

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
  testWidgets('admin QR screen keeps manual entry and offers camera scanning', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        AdminQrScreen(
          session: _session,
          service: _FakeAdminService(),
          sound: _FakeSound(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Mark present'), findsOneWidget);
    expect(find.text('Scan with camera'), findsOneWidget);

    await tester.tap(find.text('Scan with camera'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(QrCameraScannerScreen), findsOneWidget);
  });

  testWidgets('admin manual scan plays success when the student is marked', (
    tester,
  ) async {
    final service = _FakeAdminService();
    final sound = _FakeSound();
    await tester.pumpWidget(
      _app(AdminQrScreen(session: _session, service: service, sound: sound)),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField),
      'https://pathshalabondhu.top/smart-attendance/s/Xy7Kp2Qa9LmN',
    );
    await tester.tap(find.text('Mark present'));
    await tester.pumpAndSettle();

    expect(service.scanned, [
      'https://pathshalabondhu.top/smart-attendance/s/Xy7Kp2Qa9LmN',
    ]);
    expect(sound.played, ['success']);
    expect(find.text('Rahim'), findsOneWidget);
  });

  testWidgets(
    'admin manual scan plays error when attendance is already marked',
    (tester) async {
      final service = _FakeAdminService()
        ..result = const AdminScanResult(
          result: 'already',
          message: 'Attendance already marked.',
          studentName: 'Rahim',
        );
      final sound = _FakeSound();
      await tester.pumpWidget(
        _app(AdminQrScreen(session: _session, service: service, sound: sound)),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Xy7Kp2Qa9LmN');
      await tester.tap(find.text('Mark present'));
      await tester.pumpAndSettle();

      expect(sound.played, ['error']);
    },
  );

  testWidgets('admin manual scan plays error for an invalid card', (
    tester,
  ) async {
    final service = _FakeAdminService()
      ..result = const AdminScanResult(
        result: 'invalid',
        message: 'Invalid QR card.',
      );
    final sound = _FakeSound();
    await tester.pumpWidget(
      _app(AdminQrScreen(session: _session, service: service, sound: sound)),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'unknown');
    await tester.tap(find.text('Mark present'));
    await tester.pumpAndSettle();

    expect(sound.played, ['error']);
    expect(find.text('This QR card is not valid.'), findsWidgets);
  });

  testWidgets('admin refused scan plays error and shows the server message', (
    tester,
  ) async {
    final service = _FakeAdminService()
      ..scanError = const ApiException(
        kind: ApiErrorKind.validation,
        message: 'This student has left the school.',
      );
    final sound = _FakeSound();
    await tester.pumpWidget(
      _app(AdminQrScreen(session: _session, service: service, sound: sound)),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Xy7Kp2Qa9LmN');
    await tester.tap(find.text('Mark present'));
    await tester.pumpAndSettle();

    expect(sound.played, ['error']);
    expect(find.text('This student has left the school.'), findsOneWidget);
  });

  testWidgets(
    'admin camera scan returns its result while QR cards are refreshing',
    (tester) async {
      final service = _FakeAdminService();
      final pending = Completer<List<AdminQrCard>>();
      service.pendingCards = pending;

      await tester.pumpWidget(
        _app(
          AdminQrScreen(
            session: _session,
            service: service,
            sound: _FakeSound(),
          ),
        ),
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
      expect(service.cardCalls, 2);
      expect(pending.isCompleted, isFalse);
      expect(completed, isTrue);

      final outcome = await outcomeFuture;
      expect(outcome.success, isTrue);
      expect(outcome.title, 'Rahim');
      expect(outcome.message, 'Rahim marked present.');

      pending.complete(const []);
      await tester.pumpAndSettle();
    },
  );

  testWidgets('admin empty manual submission plays the error sound', (
    tester,
  ) async {
    final sound = _FakeSound();
    await tester.pumpWidget(
      _app(
        AdminQrScreen(
          session: _session,
          service: _FakeAdminService(),
          sound: sound,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mark present'));
    await tester.pumpAndSettle();

    expect(sound.played, ['error']);
    expect(find.text('Enter the QR code.'), findsOneWidget);
  });
}
