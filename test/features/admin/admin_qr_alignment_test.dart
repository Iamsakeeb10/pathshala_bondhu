import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/app/theme/app_theme.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_v1_service.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_session.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_v1_models.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_qr_screen.dart';
import 'package:pathshala_bondhu/shared/localization/app_localizations.dart';
import 'package:pathshala_bondhu/shared/utils/scan_feedback_sound.dart';

class _FakeSound implements ScanFeedbackSound {
  @override
  Future<void> playForResult(String result) async {}

  @override
  Future<void> playError() async {}

  @override
  Future<void> dispose() async {}
}

class _FakeAdminService extends AdminV1Service {
  _FakeAdminService(this.cards) : super(dio: Dio());

  final List<AdminQrCard> cards;

  @override
  Future<List<AdminClassBatch>> getClassBatches() async => const [
    AdminClassBatch(id: '1', name: 'Class 5'),
  ];

  @override
  Future<List<AdminQrCard>> getQrCards({String? classId}) async => cards;
}

const _session = AdminSession(
  user: AdminUser(id: '1', name: 'Manager', roles: ['school-admin']),
  school: AdminSchool(id: '1', name: 'Demo School', isActive: true),
  features: {'smart_attendance'},
);

Widget _app(Widget home, Locale locale) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (context, child) => MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      theme: AppTheme.lightTheme(locale),
      home: home,
    ),
  );
}

void main() {
  for (final locale in [const Locale('en'), const Locale('bn')]) {
    for (final withSubtitle in [true, false]) {
      testWidgets('alignment ${locale.languageCode} subtitle=$withSubtitle', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(375, 812);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          _app(
            AdminQrScreen(
              session: _session,
              service: _FakeAdminService([
                AdminQrCard(
                  id: '1',
                  studentId: '1',
                  name: locale.languageCode == 'bn'
                      ? 'রহিম উদ্দিন'
                      : 'Rahim Uddin',
                  className: withSubtitle ? 'Class 5' : null,
                  token: withSubtitle ? 'Xy7Kp2Qa9LmN' : null,
                ),
              ]),
              sound: _FakeSound(),
            ),
            locale,
          ),
        );
        await tester.pumpAndSettle();

        final name = locale.languageCode == 'bn'
            ? 'রহিম উদ্দিন'
            : 'Rahim Uddin';
        final nameRect = tester.getRect(find.text(name));
        final iconRect = tester.getRect(find.byIcon(Icons.refresh_rounded));
        final buttonRect = tester.getRect(
          find.ancestor(
            of: find.byIcon(Icons.refresh_rounded),
            matching: find.byType(IconButton),
          ),
        );
        final leadingRect = tester.getRect(
          find.byIcon(Icons.qr_code_2_rounded),
        );
        expect((nameRect.center.dy - iconRect.center.dy).abs(), lessThan(1));
        expect((nameRect.center.dy - leadingRect.center.dy).abs(), lessThan(1));

        if (withSubtitle) {
          final subtitleRect = tester.getRect(
            find.text('Class 5 · Xy7Kp2Qa9LmN'),
          );
          expect(subtitleRect.top - nameRect.bottom, lessThan(4));
          expect(subtitleRect.left, nameRect.left);
        }

        await tester.tapAt(buttonRect.bottomCenter - const Offset(0, 2));
        await tester.pumpAndSettle();
        expect(find.byType(Dialog), findsOneWidget);
      });
    }
  }
}
