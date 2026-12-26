import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/app/theme/app_theme.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_v1_service.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_session.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_v1_models.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_routines_screen.dart';
import 'package:pathshala_bondhu/shared/localization/app_localizations.dart';

class _FakeAdminService extends AdminV1Service {
  _FakeAdminService() : super(dio: Dio());

  @override
  Future<List<AdminClassBatch>> getClassBatches() async => const [
    AdminClassBatch(id: '9', name: 'Class Five'),
  ];

  @override
  Future<List<AdminRoutinePeriod>> getClassRoutines({String? classId}) async =>
      const [
        AdminRoutinePeriod(
          id: '12',
          className: 'Class Five',
          subjectName: 'Bangla',
          teacherName: 'Abdul Karim',
          day: 'Sunday',
          startTime: '17:58',
          endTime: '18:58',
        ),
      ];

  @override
  Future<List<AdminRoutinePeriod>> getExamRoutines({
    String? classId,
    String? academicSessionId,
    String? examId,
  }) async => const [
    AdminRoutinePeriod(
      id: '2',
      classId: '9',
      className: 'Class Five',
      subjectName: 'English',
      day: '2026-02-11',
      startTime: '09:00',
      endTime: '12:00',
      roomNumber: '100',
    ),
  ];

  @override
  Future<AdminExamRoutineIndex> getExamRoutineIndex({
    String? classId,
    String? academicSessionId,
    String? examId,
  }) async {
    return AdminExamRoutineIndex(
      periods: await getExamRoutines(
        classId: classId,
        academicSessionId: academicSessionId,
        examId: examId,
      ),
    );
  }

  @override
  Future<List<AdminAcademicSession>> getAcademicSessionRecords() async =>
      const [];

  @override
  Future<AdminPage<AdminDiaryEntry>> getDiaries({
    String? classId,
    int page = 1,
  }) async => const AdminPage(
    items: [
      AdminDiaryEntry(
        id: '8',
        className: 'Class Five',
        subjectName: 'English',
        title: 'Homework: Chapter 3',
        diaryDate: '2026-12-20',
      ),
    ],
  );
}

const _session = AdminSession(
  user: AdminUser(id: '1', name: 'Manager', roles: ['school-admin']),
  school: AdminSchool(id: '1', name: 'Demo School', isActive: true),
  features: {'class_routine', 'exams', 'diary'},
);

Widget _app(String initialTab) {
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
      home: AdminRoutinesScreen(
        session: _session,
        service: _FakeAdminService(),
        initialTab: initialTab,
      ),
    ),
  );
}

void main() {
  testWidgets('class routine entries are laid out and visible', (tester) async {
    await tester.pumpWidget(_app('class'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('Bangla'), findsWidgets);
    expect(find.textContaining('5:58 PM – 6:58 PM'), findsOneWidget);
    expect(find.textContaining('17:58'), findsNothing);
  });

  testWidgets('exam routine entries are laid out and visible', (tester) async {
    await tester.pumpWidget(_app('exam'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('English'), findsWidgets);
    expect(find.textContaining('9:00 AM – 12:00 PM'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
    expect(
      find.byKey(const ValueKey('admin_exam_routines_add_button')),
      findsOneWidget,
    );
  });

  testWidgets('diary entries are laid out and visible', (tester) async {
    await tester.pumpWidget(_app('diary'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Homework: Chapter 3'), findsOneWidget);
  });
}
