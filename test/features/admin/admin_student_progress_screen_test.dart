import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/app/theme/app_theme.dart';
import 'package:pathshala_bondhu/core/network/api_exception.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_form_models.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_session.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_student_progress_screen.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_students_service.dart';
import 'package:pathshala_bondhu/features/student_progress/data/progress_service.dart';
import 'package:pathshala_bondhu/features/student_progress/models/progress_models.dart';
import 'package:pathshala_bondhu/shared/localization/app_localizations.dart';

class _FakeProgressService extends ProgressService {
  _FakeProgressService({this.forbidden = false});

  final bool forbidden;

  @override
  Future<AdminProgressList> getAdminProgress({
    String period = 'day',
    String? date,
    String? classId,
    int page = 1,
  }) async {
    if (forbidden) {
      throw const ApiException(
        kind: ApiErrorKind.forbidden,
        message: 'You do not have permission to do this.',
      );
    }
    return const AdminProgressList(
      period: 'day',
      from: '2026-12-21',
      to: '2026-12-21',
      toppers: [
        ProgressTopper(
          rank: 1,
          score: 96,
          daysRated: 1,
          student: ProgressStudent(id: 41, name: 'Rahim', rollNo: '12'),
        ),
      ],
      students: [
        AdminProgressStudent(
          student: ProgressStudent(
            id: 41,
            name: 'Rahim',
            className: 'Class 5',
            rollNo: '12',
          ),
          score: 96,
          rank: 1,
          daysRated: 1,
        ),
      ],
    );
  }
}

class _FakeStudentsService extends AdminStudentsService {
  @override
  Future<List<AdminOption>> getClasses() async {
    return const [AdminOption(id: '4', label: 'Class 5')];
  }
}

AdminSession _session({AdminAccess? access, Set<String>? features}) {
  return AdminSession(
    user: const AdminUser(
      id: '1',
      name: 'School Manager',
      email: 'manager@example.com',
      roles: ['school-admin'],
    ),
    school: const AdminSchool(id: '1', name: 'Demo School', isActive: true),
    features: features ?? const {'student_progress'},
    access: access,
    menu: const [],
  );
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
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('admin progress filter sheet opens and applies', (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _app(
        AdminStudentProgressScreen(
          session: _session(),
          service: _FakeProgressService(),
          studentsService: _FakeStudentsService(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Rahim'), findsWidgets);
    expect(find.text('96%'), findsWidgets);
    await tester.tap(
      find.byKey(const ValueKey('admin_progress_filter_button')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Filters'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('admin_progress_filter_week')));
    await tester.pump();
    await tester.tap(find.text('Apply filters'));
    await tester.pumpAndSettle();
    expect(find.text('Filters'), findsNothing);
  });

  testWidgets('staff without view permission sees the forbidden state', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _app(
        AdminStudentProgressScreen(
          session: _session(
            access: const AdminAccess(
              role: 'Office assistant',
              permissions: {
                'students': {'view'},
              },
              seeFinance: false,
            ),
          ),
          service: _FakeProgressService(),
          studentsService: _FakeStudentsService(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Rahim'), findsNothing);
    expect(find.text('Access denied'), findsOneWidget);
    expect(find.text('You do not have permission to do this.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('admin progress stays usable on a small phone width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _app(
        AdminStudentProgressScreen(
          session: _session(),
          service: _FakeProgressService(),
          studentsService: _FakeStudentsService(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Rahim'), findsWidgets);
    expect(find.text('Student progress'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('admin progress API forbidden shows the forbidden state', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _app(
        AdminStudentProgressScreen(
          session: _session(),
          service: _FakeProgressService(forbidden: true),
          studentsService: _FakeStudentsService(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Rahim'), findsNothing);
    expect(find.text('Access denied'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
