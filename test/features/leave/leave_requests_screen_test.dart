import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/app/theme/app_theme.dart';
import 'package:pathshala_bondhu/core/network/api_exception.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_api_helper.dart';
import 'package:pathshala_bondhu/features/leave/data/leave_service.dart';
import 'package:pathshala_bondhu/features/leave/models/leave_models.dart';
import 'package:pathshala_bondhu/features/leave/presentation/leave_requests_screen.dart';
import 'package:pathshala_bondhu/shared/localization/app_localizations.dart';

class _FakeLeaveService extends LeaveService {
  _FakeLeaveService() : super(api: AdminApiHelper(dio: Dio()));

  Object? listError;
  LeaveCollection collection = const LeaveCollection();

  @override
  Future<LeaveCollection> getTeacherLeaves() async {
    if (listError != null) throw listError!;
    return collection;
  }

  @override
  Future<void> cancelTeacherLeave(String leaveId) async {
    if (listError != null) throw listError!;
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
  testWidgets('teacher leave shows the server message on 403', (tester) async {
    final service = _FakeLeaveService()
      ..listError = const ApiException(
        kind: ApiErrorKind.forbidden,
        message: 'Your plan does not include Leave management.',
      );

    await tester.pumpWidget(
      _app(LeaveRequestsScreen(scope: LeaveScope.teacher, service: service)),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Your plan does not include Leave management.'),
      findsOneWidget,
    );
    expect(find.text('My Leave'), findsOneWidget);
    expect(find.text('Apply or cancel leave'), findsOneWidget);
  });

  testWidgets('pending teacher leave cancel shows server message on 403', (
    tester,
  ) async {
    final service = _FakeLeaveService()
      ..collection = const LeaveCollection(
        leaves: [
          LeaveApplicationInfo(
            id: '7',
            leaveTypeName: 'Sick',
            startDate: '2026-12-22',
            endDate: '2026-12-23',
            reason: 'Fever',
            status: 'pending',
          ),
        ],
      );

    await tester.pumpWidget(
      _app(LeaveRequestsScreen(scope: LeaveScope.teacher, service: service)),
    );
    await tester.pumpAndSettle();

    service.listError = const ApiException(
      kind: ApiErrorKind.forbidden,
      message: 'Your plan does not include Leave management.',
    );

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(
      find.text('Your plan does not include Leave management.'),
      findsOneWidget,
    );
  });
}
