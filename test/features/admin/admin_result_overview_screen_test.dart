import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/app/theme/app_theme.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_v1_service.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_session.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_exams_screen.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_result_overview_screen.dart';
import 'package:pathshala_bondhu/shared/localization/app_localizations.dart';

class _Adapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final path = options.path;
    Object body;
    if (path.contains('/results/publish-list')) {
      body = {
        'success': true,
        'data': {
          'results': [
            {
              'key': '9|5',
              'class_id': 9,
              'class_name': 'Class Five',
              'exam_id': 5,
              'exam_name': 'First exam',
              'students_count': 4,
              'status': 'draft',
            },
            {
              'key': '10|7',
              'class_id': 10,
              'class_name': 'Class Four',
              'exam_id': 7,
              'exam_name': 'Annual exam',
              'students_count': 1,
              'status': 'published',
            },
          ],
          'years': [2025, 2026],
          'filters': {'year': 2026},
        },
      };
    } else if (path.contains('/results/semesters')) {
      body = {
        'success': true,
        'data': {
          'semesters': [
            {'id': 1, 'name': '1st Semester', 'weight': 40},
            {'id': 2, 'name': '2nd Semester', 'weight': 60},
          ],
          'students': [
            {
              'student_id': 1,
              'student_name': 'Arafat Hossain',
              'roll_no': 1,
              'semester_results': [
                {
                  'semester_id': 1,
                  'gpa': 3.5,
                  'grade': 'A-',
                  'percentage': 65.45,
                },
              ],
              'annual': {
                'gpa': 3.5,
                'grade': 'A-',
                'percentage': 65.45,
                'provisional': true,
              },
            },
          ],
        },
      };
    } else if (path.endsWith('/admin/results')) {
      body = {
        'success': true,
        'data': {
          'results': {
            'current_page': 1,
            'last_page': 1,
            'data': [
              {
                'key': '16-5',
                'student_id': 16,
                'exam_id': 5,
                'student_name': 'Rifat Hasan',
                'roll_no': 4,
                'class_name': 'Class Four',
                'exam_name': 'First exam',
                'total_marks': 488,
                'average_gpa': 5,
              },
              {
                'key': '39-7',
                'student_id': 39,
                'exam_id': 7,
                'student_name': 'Mobile student 2',
                'roll_no': 22,
                'class_name': 'Class Five',
                'exam_name': 'Annual exam',
                'total_marks': 460,
                'average_gpa': 5,
              },
            ],
          },
          'classes': [
            {'id': 9, 'name': 'Class Five'},
            {'id': 10, 'name': 'Class Four'},
          ],
          'exams': [
            {'id': 5, 'name': 'First exam'},
            {'id': 7, 'name': 'Annual exam'},
          ],
          'years': [2025, 2026],
          'filters': {'year': 2026},
        },
      };
    } else if (path.contains('/classes')) {
      body = {
        'success': true,
        'data': {
          'classes': [
            {'id': 10, 'name': 'Class Four', 'students_count': 19},
          ],
        },
      };
    } else if (path.contains('/exams')) {
      body = {
        'success': true,
        'data': {
          'exams': [
            {'id': 5, 'name': 'First exam', 'is_active': true},
          ],
        },
      };
    } else {
      body = {
        'success': true,
        'data': {'semesters': []},
      };
    }
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

AdminV1Service _service(_Adapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'));
  dio.httpClientAdapter = adapter;
  return AdminV1Service(
    dio: dio,
    retryDelays: const [Duration.zero],
    sleep: (_) async {},
  );
}

const _session = AdminSession(
  user: AdminUser(id: '1', name: 'School Manager', roles: ['school-admin']),
  school: AdminSchool(id: '1', name: 'Demo School', isActive: true),
  features: {'results', 'exams'},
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
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(390, 844);
    view.devicePixelRatio = 1;
  });

  testWidgets('exams screen opens all results, semester results, and publish', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(AdminExamsScreen(session: _session, service: _service(_Adapter()))),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('admin_all_results_link')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('admin_semester_results_link')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('admin_publish_result_link')),
      findsOneWidget,
    );
  });

  testWidgets('all results lists students from different classes and exams', (
    tester,
  ) async {
    final adapter = _Adapter();
    await tester.pumpWidget(
      _app(
        AdminAllResultsScreen(session: _session, service: _service(adapter)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Result Management'), findsOneWidget);
    expect(find.text('Rifat Hasan'), findsOneWidget);
    expect(find.text('Mobile student 2'), findsOneWidget);
    expect(find.textContaining('Class Four'), findsWidgets);
    expect(find.textContaining('Annual exam'), findsWidgets);
    expect(find.text('488'), findsOneWidget);
    final request = adapter.requests.firstWhere(
      (item) => item.path.endsWith('/admin/results'),
    );
    expect(request.queryParameters.containsKey('class_id'), isFalse);
    expect(request.queryParameters.containsKey('exam_id'), isFalse);
  });

  testWidgets('publication lists class and exam groups with status', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        AdminResultPublicationScreen(
          session: _session,
          service: _service(_Adapter()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Result Publication'), findsOneWidget);
    expect(find.text('Class Five'), findsWidgets);
    expect(find.textContaining('First exam'), findsWidgets);
    expect(
      find.byKey(const ValueKey('admin_publish_result_filter_button')),
      findsOneWidget,
    );
    expect(find.text('Filter'), findsNothing);
    expect(find.text('Draft'), findsOneWidget);
    expect(find.text('Published'), findsOneWidget);
    expect(find.text('Publish selected'), findsOneWidget);
    expect(find.text('Unpublish selected'), findsOneWidget);
  });

  testWidgets('semester results show semester and annual columns', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        AdminSemesterResultsScreen(
          session: _session,
          service: _service(_Adapter()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Semester Results'), findsOneWidget);
    expect(find.text('Arafat Hossain'), findsOneWidget);
    expect(find.text('1st Semester'), findsWidgets);
    expect(find.text('2nd Semester'), findsWidgets);
    expect(find.textContaining('Annual weights'), findsOneWidget);
    expect(find.text('3.50 · A-'), findsWidgets);
    expect(find.text('65.45%'), findsWidgets);
    expect(find.text('Provisional'), findsOneWidget);
  });
}
