import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/app/theme/app_theme.dart';
import 'package:pathshala_bondhu/core/network/api_exception.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_fees_service.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_students_service.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_v1_service.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_fees.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_form_models.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_session.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_v1_models.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_admission_form_screen.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_class_fee_form_screen.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_classes_screen.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_fee_type_form_screen.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_fees_screen.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_routines_screen.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_sessions_screen.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_staff_list_screen.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_subjects_screen.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_teacher_form_screen.dart';
import 'package:pathshala_bondhu/features/admin/utils/admin_navigation.dart';
import 'package:pathshala_bondhu/shared/localization/app_localizations.dart';

class _JsonAdapter implements HttpClientAdapter {
  _JsonAdapter(this.payload);

  final Map<String, dynamic> payload;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      jsonEncode(payload),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const _admin = AdminSession(
  user: AdminUser(id: '1', name: 'Manager', roles: ['school-admin']),
  school: AdminSchool(id: '1', name: 'Demo School', isActive: true),
  features: {
    'Fee collection',
    'Exams & grading',
    'class_routine',
    'exams',
    'diary',
  },
);

AdminSession _staff({
  required Map<String, Set<String>> permissions,
  bool seeFinance = false,
}) {
  return AdminSession(
    user: const AdminUser(id: '2', name: 'Staff'),
    school: const AdminSchool(id: '1', name: 'Demo School', isActive: true),
    features: _admin.features,
    access: AdminAccess(
      role: 'Staff',
      permissions: permissions,
      seeFinance: seeFinance,
    ),
  );
}

Widget _app(Widget home) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    minTextAdapt: true,
    splitScreenMode: true,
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

Future<void> _setPhone(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

class _FeesStub implements AdminFeesService {
  List<AdminFeeType> types = const [
    AdminFeeType(id: '1', name: 'Tuition'),
    AdminFeeType(id: '2', name: 'Old fee', isActive: false),
  ];
  Object? saveError;
  Map<String, dynamic>? lastType;
  num? lastAmount;
  int loadCount = 0;

  @override
  Future<AdminMonthlyFeePage> getMonthlyFees({
    String? classId,
    String? month,
    int? year,
    String? status,
    String? search,
    int page = 1,
  }) async {
    loadCount++;
    return AdminMonthlyFeePage(items: const [], page: page, total: 0);
  }

  @override
  Future<List<AdminFeeType>> getFeeTypes() async => types;

  @override
  Future<AdminFeeTypeFormOptions> getFeeTypeCreateOptions() async =>
      const AdminFeeTypeFormOptions();

  @override
  Future<AdminFeeTypeFormOptions> getFeeTypeEditOptions(String id) async {
    final type = types.firstWhere((item) => item.id == id);
    return AdminFeeTypeFormOptions(
      currentValues: {
        'name': type.name,
        'description': type.description,
        'is_active': type.isActive,
      },
    );
  }

  @override
  Future<AdminMutationResult> createFeeType({
    required String name,
    String? description,
    bool isActive = true,
  }) async {
    final error = saveError;
    if (error != null) throw error;
    lastType = {'name': name, 'is_active': isActive};
    types = [...types, AdminFeeType(id: '3', name: name, isActive: isActive)];
    return const AdminMutationResult(message: 'Fee type saved');
  }

  @override
  Future<AdminMutationResult> updateFeeType(
    String id, {
    required String name,
    String? description,
    bool isActive = true,
  }) async {
    lastType = {'id': id, 'name': name};
    return const AdminMutationResult(message: 'Fee type updated');
  }

  @override
  Future<List<AdminMonthlyFeeAmount>> getMonthlyFeeAmounts() async => const [
    AdminMonthlyFeeAmount(
      id: '9',
      classId: '5',
      className: 'Class Five',
      amount: 1200,
    ),
  ];

  @override
  Future<AdminMonthlyFeeAmountOptions>
  getMonthlyFeeAmountCreateOptions() async =>
      const AdminMonthlyFeeAmountOptions(
        classes: [AdminOption(id: '5', label: 'Class Five')],
      );

  @override
  Future<AdminMonthlyFeeAmountOptions> getMonthlyFeeAmountEditOptions(
    String id,
  ) async => const AdminMonthlyFeeAmountOptions(
    classes: [AdminOption(id: '5', label: 'Class Five')],
    currentValues: {'class_id': '5', 'amount': 1200, 'status': 'active'},
  );

  @override
  Future<AdminMutationResult> updateMonthlyFeeAmount(
    String id, {
    required String classId,
    required num amount,
    String status = 'active',
  }) async {
    final error = saveError;
    if (error != null) throw error;
    lastAmount = amount;
    return const AdminMutationResult(message: 'Monthly fee updated');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _V1Stub extends AdminV1Service {
  _V1Stub() : super(dio: Dio(), retryDelays: const [], sleep: (_) async {});

  List<AdminClassBatch> classes = const [
    AdminClassBatch(id: '5', name: 'Class Five'),
  ];
  List<AdminOption> subjects = const [];
  List<AdminAcademicSession> sessions = const [];
  List<AdminSubjectRecord> subjectRecords = const [];
  List<AdminGradeSystem> gradeSystems = const [];
  List<AdminRoutinePeriod> examRoutines = const [
    AdminRoutinePeriod(
      id: '2',
      classId: '5',
      className: 'Class Five',
      subjectId: '3',
      subjectName: 'English',
      examId: '4',
      day: '2026-02-11',
      startTime: '09:00',
      endTime: '12:00',
      roomNumber: '100',
    ),
  ];
  AdminMonthlyFeeAmount? monthlyFee;
  Object? loadError;
  Object? saveError;
  int loadCount = 0;
  Map<String, dynamic>? lastExamSave;
  String? lastTeacherEmail;
  bool createdTeacher = false;
  AdminMutationResult teacherResult = const AdminMutationResult(
    message: 'Teacher created',
    credentials: [
      AdminCredential(
        title: 'Nasrin Akter',
        fields: {'email': 'nasrin@school.com', 'password': 'secret1'},
      ),
    ],
  );

  Never _fail(Object error) => throw error;

  @override
  Future<List<AdminClassBatch>> getClassBatches() async {
    loadCount++;
    final error = loadError;
    if (error != null) _fail(error);
    return classes;
  }

  @override
  Future<List<AdminOption>> getSubjects() async => subjects;

  @override
  Future<AdminClassBatch?> getClassDetails(String classId) async {
    for (final item in classes) {
      if (item.id == classId) return item;
    }
    return null;
  }

  @override
  Future<AdminMonthlyFeeAmount?> findMonthlyFeeAmountForClass(
    String classId,
  ) async => monthlyFee;

  @override
  Future<List<AdminAcademicSession>> getAcademicSessionRecords() async {
    loadCount++;
    final error = loadError;
    if (error != null) _fail(error);
    return sessions;
  }

  @override
  Future<void> getAcademicSessionCreateOptions() async {}

  @override
  Future<AdminMutationResult> createAcademicSession({
    required String title,
    bool isCurrent = false,
  }) async {
    final error = saveError;
    if (error != null) _fail(error);
    sessions = [
      ...sessions,
      AdminAcademicSession(id: '8', title: title, isCurrent: isCurrent),
    ];
    return const AdminMutationResult(message: 'Session created');
  }

  @override
  Future<AdminPage<AdminPerson>> getTeachers({
    String? search,
    int page = 1,
  }) async => const AdminPage(items: [], page: 1, total: 0);

  @override
  Future<void> getTeacherCreateOptions() async {}

  @override
  Future<AdminMutationResult> createTeacher({
    required String name,
    required String email,
    required String password,
    String? department,
    String? specialization,
    String? hireDate,
    String? bio,
    MultipartFile? avatar,
  }) async {
    final error = saveError;
    if (error != null) _fail(error);
    createdTeacher = true;
    lastTeacherEmail = email;
    return teacherResult;
  }

  @override
  Future<List<AdminSubjectRecord>> getSubjectRecords() async {
    loadCount++;
    final error = loadError;
    if (error != null) _fail(error);
    return subjectRecords;
  }

  @override
  Future<List<AdminGradeSystem>> getGradeSystems() async => gradeSystems;

  @override
  Future<AdminFormOptions> getSubjectCreateOptions() async {
    return AdminFormOptions(
      raw: {
        'grade_systems': [
          for (final item in gradeSystems) {'id': item.id, 'name': item.name},
        ],
      },
    );
  }

  @override
  Future<void> getGradeSystemCreateOptions() async {}

  @override
  Future<AdminMutationResult> createGradeSystem({
    required String name,
    required int maxMarks,
    required int passMarks,
  }) async {
    gradeSystems = [
      ...gradeSystems,
      AdminGradeSystem(
        id: '1',
        name: name,
        maxMarks: maxMarks,
        passMarks: passMarks,
      ),
    ];
    return const AdminMutationResult(message: 'Grade system created');
  }

  @override
  Future<AdminMutationResult> createSubject({
    required String name,
    required String gradeSystemId,
    String? code,
    int? maxMarks,
    List<String> classIds = const [],
  }) async {
    final error = saveError;
    if (error != null) _fail(error);
    subjectRecords = [
      ...subjectRecords,
      AdminSubjectRecord(id: '3', name: name, gradeSystemId: gradeSystemId),
    ];
    return const AdminMutationResult(message: 'Subject created');
  }

  @override
  Future<List<AdminRoutinePeriod>> getExamRoutines({
    String? classId,
    String? academicSessionId,
    String? examId,
  }) async {
    loadCount++;
    final error = loadError;
    if (error != null) _fail(error);
    return examRoutines;
  }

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
      sessions: const [
        AdminOption(id: '8', label: '2027', raw: {'is_current': true}),
      ],
    );
  }

  @override
  Future<AdminRoutineOptions> getExamRoutineCreateOptions() async {
    return const AdminRoutineOptions(
      classes: [AdminOption(id: '5', label: 'Class Five')],
      subjects: [AdminOption(id: '3', label: 'English')],
      exams: [AdminOption(id: '4', label: 'Model Test')],
    );
  }

  @override
  Future<AdminRoutineOptions> getExamRoutineEditOptions(String id) async {
    return const AdminRoutineOptions(
      classes: [AdminOption(id: '5', label: 'Class Five')],
      subjects: [AdminOption(id: '3', label: 'English')],
      exams: [AdminOption(id: '4', label: 'Model Test')],
      current: {
        'exam_id': '4',
        'class_id': '5',
        'subject_id': '3',
        'date': '2026-02-11',
        'start_time': '09:00',
        'end_time': '12:00',
        'room_number': '100',
      },
    );
  }

  @override
  Future<AdminMutationResult> createExamRoutine(
    Map<String, dynamic> fields,
  ) async {
    final error = saveError;
    if (error != null) _fail(error);
    lastExamSave = fields;
    return const AdminMutationResult(message: 'Saved');
  }

  @override
  Future<AdminMutationResult> updateExamRoutine(
    String id,
    Map<String, dynamic> fields,
  ) async {
    final error = saveError;
    if (error != null) _fail(error);
    lastExamSave = {'id': id, ...fields};
    return const AdminMutationResult(message: 'Updated');
  }
}

class _AdmissionStub implements AdminStudentsService {
  final List<AdminOption> sessions = const [];

  @override
  Future<AdminFormOptions> getAdmissionCreateOptions() async {
    return AdminFormOptions(
      classes: const [AdminOption(id: '5', label: 'Class Five')],
      sessions: sessions,
      feeTypes: const [AdminOption(id: '1', label: 'Admission Fee')],
    );
  }

  @override
  Future<AdminFormOptions> getStudentCreateOptions() async =>
      const AdminFormOptions();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Finder _input(int index) => find.byType(TextFormField).at(index);

Future<void> _enter(WidgetTester tester, int index, String value) async {
  final field = _input(index);
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('fee type add is hidden for a view-only staff user', (
    tester,
  ) async {
    await _setPhone(tester);
    await tester.pumpWidget(
      _app(
        AdminFeesScreen(
          session: _staff(
            permissions: {
              'fee_collection': {'view'},
            },
            seeFinance: true,
          ),
          service: _FeesStub(),
          navigationRequest: const AdminNavigationRequest(
            tab: 'fees',
            section: 'types',
            sequence: 1,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tuition'), findsOneWidget);
    expect(find.text('Old fee'), findsOneWidget);
    expect(find.byKey(const ValueKey('admin_fees_type_button')), findsNothing);
  });

  testWidgets('fee type add is shown when the user can add fees', (
    tester,
  ) async {
    await _setPhone(tester);
    await tester.pumpWidget(
      _app(
        AdminFeesScreen(
          session: _admin,
          service: _FeesStub(),
          navigationRequest: const AdminNavigationRequest(
            tab: 'fees',
            section: 'types',
            sequence: 1,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('admin_fees_type_button')),
      findsOneWidget,
    );
  });

  testWidgets('fee type list refreshes after a successful create', (
    tester,
  ) async {
    await _setPhone(tester);
    final service = _FeesStub();
    await tester.pumpWidget(
      _app(
        AdminFeesScreen(
          session: _admin,
          service: service,
          navigationRequest: const AdminNavigationRequest(
            tab: 'fees',
            section: 'types',
            sequence: 1,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Session Fee'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('admin_fees_type_button')));
    await tester.pumpAndSettle();
    await _enter(tester, 0, 'Session Fee');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Session Fee'), findsOneWidget);
    expect(service.lastType?['name'], 'Session Fee');
  });

  testWidgets('fee type create shows a duplicate-name field error', (
    tester,
  ) async {
    await _setPhone(tester);
    final service = _FeesStub()
      ..saveError = const ApiException(
        kind: ApiErrorKind.validation,
        statusCode: 422,
        message: 'The given data was invalid.',
        fieldErrors: {
          'name': ['The name has already been taken.'],
        },
      );
    await tester.pumpWidget(
      _app(AdminFeeTypeFormScreen(session: _admin, service: service)),
    );
    await tester.pumpAndSettle();

    await _enter(tester, 0, 'Tuition');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('The name has already been taken.'), findsOneWidget);
    expect(find.text('Tuition'), findsOneWidget);
  });

  testWidgets('class fee edit confirms the changed amount before saving', (
    tester,
  ) async {
    await _setPhone(tester);
    final service = _FeesStub();
    await tester.pumpWidget(
      _app(
        AdminClassFeeFormScreen(
          session: _admin,
          amountId: '9',
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _enter(tester, 0, '1500');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Change this batch fee?'), findsOneWidget);
    expect(service.lastAmount, isNull);

    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(service.lastAmount, 1500);
  });

  testWidgets('class fee edit keeps the old amount after a failed save', (
    tester,
  ) async {
    await _setPhone(tester);
    final service = _FeesStub()
      ..saveError = const ApiException(
        kind: ApiErrorKind.server,
        statusCode: 500,
        message: 'Could not save the fee.',
      );
    await tester.pumpWidget(
      _app(
        AdminClassFeeFormScreen(
          session: _admin,
          amountId: '9',
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _enter(tester, 0, '1500');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(find.text('Could not save the fee.'), findsOneWidget);
    expect(find.text('1500'), findsOneWidget);
    expect(service.lastAmount, isNull);
  });

  testWidgets('existing batch fee opens the edit form', (tester) async {
    await _setPhone(tester);
    final v1 = _V1Stub()
      ..monthlyFee = const AdminMonthlyFeeAmount(
        id: '9',
        classId: '5',
        className: 'Class Five',
        amount: 1200,
      );
    await tester.pumpWidget(
      _app(
        AdminClassesScreen(
          session: _admin,
          service: v1,
          feesService: _FeesStub(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Class Five'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit class monthly fee'));
    await tester.pumpAndSettle();

    expect(find.text('Edit class monthly fee'), findsWidgets);
    expect(find.text('Class Five'), findsWidgets);
    expect(find.text('1200'), findsWidgets);
  });

  testWidgets('session list shows empty, 403, and retry states', (
    tester,
  ) async {
    await _setPhone(tester);
    final service = _V1Stub();
    await tester.pumpWidget(
      _app(
        AdminSessionsScreen(
          key: const ValueKey('sessions-empty'),
          session: _admin,
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Add a session before admitting a student.'),
      findsOneWidget,
    );

    service.loadError = const ApiException(
      kind: ApiErrorKind.forbidden,
      statusCode: 403,
      message: 'Forbidden',
    );
    await tester.pumpWidget(
      _app(
        AdminSessionsScreen(
          key: const ValueKey('sessions-403'),
          session: _admin,
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Access denied'), findsOneWidget);

    service.loadError = const ApiException(
      kind: ApiErrorKind.server,
      statusCode: 500,
      message: 'Sessions unavailable',
    );
    await tester.pumpWidget(
      _app(
        AdminSessionsScreen(
          key: const ValueKey('sessions-retry'),
          session: _admin,
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sessions unavailable'), findsOneWidget);

    service.loadError = null;
    service.sessions = const [
      AdminAcademicSession(id: '1', title: '2026', isCurrent: true),
    ];
    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();
    expect(find.text('2026'), findsOneWidget);
  });

  testWidgets('session create shows a duplicate title error', (tester) async {
    await _setPhone(tester);
    final service = _V1Stub()
      ..saveError = const ApiException(
        kind: ApiErrorKind.validation,
        statusCode: 422,
        message: 'The given data was invalid.',
        fieldErrors: {
          'title': ['The title has already been taken.'],
        },
      );
    await tester.pumpWidget(
      _app(AdminSessionsScreen(session: _admin, service: service)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('admin_sessions_add_button')));
    await tester.pumpAndSettle();
    await _enter(tester, 0, '2026');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('The title has already been taken.'), findsOneWidget);
    expect(find.text('2026'), findsWidgets);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
  });

  testWidgets('admission shows a message when no academic session exists', (
    tester,
  ) async {
    await _setPhone(tester);
    await tester.pumpWidget(
      _app(
        AdminAdmissionFormScreen(session: _admin, service: _AdmissionStub()),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Add an academic session before admitting a student.'),
      findsOneWidget,
    );
  });

  testWidgets('teacher create shows credentials once', (tester) async {
    await _setPhone(tester);
    final service = _V1Stub();
    await tester.pumpWidget(
      _app(AdminTeacherFormScreen(session: _admin, service: service)),
    );
    await tester.pumpAndSettle();

    await _enter(tester, 0, 'Nasrin Akter');
    await _enter(tester, 1, 'nasrin@school.com');
    await _enter(tester, 2, 'secret1');
    await tester.tap(find.text('Save'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Login credentials'), findsOneWidget);
    expect(find.textContaining('nasrin@school.com'), findsWidgets);

    await tester.tapAt(const Offset(10, 10));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(service.createdTeacher, isTrue);
  });

  testWidgets('teacher create keeps a short password on the form', (
    tester,
  ) async {
    await _setPhone(tester);
    await tester.pumpWidget(
      _app(AdminTeacherFormScreen(session: _admin, service: _V1Stub())),
    );
    await tester.pumpAndSettle();

    await _enter(tester, 0, 'Nasrin Akter');
    await _enter(tester, 1, 'nasrin@school.com');
    await _enter(tester, 2, '123');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(
      find.text('Password must be at least 6 characters.'),
      findsOneWidget,
    );
  });

  testWidgets('empty teacher list still offers add for a creator', (
    tester,
  ) async {
    await _setPhone(tester);
    await tester.pumpWidget(
      _app(
        AdminStaffListScreen(
          session: _admin,
          kind: AdminStaffKind.teacher,
          service: _V1Stub(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No teachers found.'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('admin_teachers_add_button')),
      findsOneWidget,
    );
  });

  testWidgets('subject create shows the no-grade-system empty state', (
    tester,
  ) async {
    await _setPhone(tester);
    await tester.pumpWidget(
      _app(AdminSubjectsScreen(session: _admin, service: _V1Stub())),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('admin_subjects_add_button')));
    await tester.pumpAndSettle();

    expect(
      find.text('Add a grade system before creating a subject.'),
      findsWidgets,
    );
    expect(find.text('New grade system'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
  });

  testWidgets('subject create can save after a grade system exists', (
    tester,
  ) async {
    await _setPhone(tester);
    final service = _V1Stub()
      ..gradeSystems = const [
        AdminGradeSystem(
          id: '1',
          name: 'Hundred',
          maxMarks: 100,
          passMarks: 33,
        ),
      ];
    await tester.pumpWidget(
      _app(AdminSubjectsScreen(session: _admin, service: service)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('admin_subjects_add_button')));
    await tester.pumpAndSettle();
    await _enter(tester, 0, 'Mathematics');
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hundred').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Subject created.'), findsOneWidget);
    expect(find.text('Mathematics'), findsOneWidget);
  });

  testWidgets('exam routine empty, retry, create, and edit work', (
    tester,
  ) async {
    await _setPhone(tester);
    final service = _V1Stub()..examRoutines = const [];
    await tester.pumpWidget(
      _app(
        AdminRoutinesScreen(
          key: const ValueKey('exam-empty'),
          session: _admin,
          service: service,
          initialTab: 'exam',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No routine periods found.'), findsOneWidget);

    service.loadError = const ApiException(
      kind: ApiErrorKind.server,
      statusCode: 500,
      message: 'Routines unavailable',
    );
    await tester.pumpWidget(
      _app(
        AdminRoutinesScreen(
          key: const ValueKey('exam-retry'),
          session: _admin,
          service: service,
          initialTab: 'exam',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Routines unavailable'), findsOneWidget);

    service.loadError = null;
    service.examRoutines = const [
      AdminRoutinePeriod(
        id: '2',
        classId: '5',
        className: 'Class Five',
        subjectId: '3',
        subjectName: 'English',
        examId: '4',
        day: '2026-02-11',
        startTime: '09:00',
        endTime: '12:00',
      ),
    ];
    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();
    expect(find.textContaining('English'), findsWidgets);

    await tester.tap(find.textContaining('English').first);
    await tester.pumpAndSettle();
    expect(find.text('Edit model-test routine'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, '101');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(service.lastExamSave?['id'], '2');
    expect(service.lastExamSave?['room_number'], '101');

    service.saveError = const ApiException(
      kind: ApiErrorKind.validation,
      statusCode: 422,
      message: 'The given data was invalid.',
      fieldErrors: {
        'end_time': ['The end time must be after start time.'],
      },
    );
    await tester.tap(find.textContaining('English').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('The end time must be after start time.'), findsWidgets);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
  });

  testWidgets('view-only exam user cannot add or edit a routine', (
    tester,
  ) async {
    await _setPhone(tester);
    await tester.pumpWidget(
      _app(
        AdminRoutinesScreen(
          session: _staff(
            permissions: {
              'exams & grading': {'view'},
            },
          ),
          service: _V1Stub(),
          initialTab: 'exam',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('admin_exam_routines_add_button')),
      findsNothing,
    );
    expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
  });

  test('live camelCase payloads parse for coaching setup', () {
    final credentials = AdminMutationResult.fromJson({
      'success': true,
      'credentials': {
        'title': 'Teacher login',
        'items': [
          {'label': 'Email', 'value': 'shakib@gmail.com'},
          {'label': 'Password', 'value': '123456'},
        ],
      },
    });
    expect(credentials.credentials.single.title, 'Teacher login');
    expect(credentials.credentials.single.fields['Email'], 'shakib@gmail.com');
    expect(credentials.credentials.single.fields.containsKey('value'), isFalse);

    final teacher = AdminPerson.fromJson({
      'teacher': {
        'id': 16,
        'name': 'Shakib',
        'email': 'shakib@gmail.com',
        'department': 'Science',
      },
    });
    expect(teacher.name, 'Shakib');
    expect(teacher.email, 'shakib@gmail.com');
  });

  test('grade systems list reads the live gradeSystems key', () async {
    final adapter = _JsonAdapter({
      'success': true,
      'data': {
        'gradeSystems': {
          'data': [
            {'id': 5, 'name': '100-Mark System', 'max_marks': 100},
          ],
        },
      },
    });
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'));
    dio.httpClientAdapter = adapter;
    final service = AdminV1Service(
      dio: dio,
      retryDelays: const [],
      sleep: (_) async {},
    );

    final systems = await service.getGradeSystems();
    expect(systems, hasLength(1));
    expect(systems.single.name, '100-Mark System');
  });
}
