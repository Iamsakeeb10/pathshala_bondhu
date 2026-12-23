import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/app/theme/app_theme.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_parents_service.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_students_service.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_admission.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_form_models.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_parent.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_session.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_student.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_admission_form_screen.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_parent_form_screen.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_students_screen.dart';
import 'package:pathshala_bondhu/features/admin/utils/admin_navigation.dart';
import 'package:pathshala_bondhu/shared/localization/app_localizations.dart';

class _StubStudentsService implements AdminStudentsService {
  final AdminStudent student = const AdminStudent(
    id: '1',
    name: 'Rahim',
    classId: '1',
    className: 'Class One',
    sessionName: '2026',
    rollNo: '7',
    status: 'active',
    parentId: '1',
    parentName: 'Karim',
    parentPhone: '01700000000',
  );

  final AdminAdmission admission = const AdminAdmission(
    id: '21',
    studentId: '1',
    studentName: 'Rahim',
    className: 'Class One',
    rollNo: '7',
    admissionDate: '2026-01-02',
    totalAmount: 1500,
    feeItems: [
      AdminAdmissionFeeLine(
        feeTypeId: '5',
        feeTypeName: 'Admission Fee',
        amount: 1500,
      ),
    ],
  );

  final AdminFormOptions options = const AdminFormOptions(
    classes: [AdminOption(id: '1', label: 'Class One')],
    sessions: [AdminOption(id: '2', label: '2026')],
    feeTypes: [AdminOption(id: '5', label: 'Admission Fee')],
  );

  final List<Map<String, dynamic>> requests = [];

  @override
  Future<List<AdminOption>> getClasses() async {
    return const [
      AdminOption(id: '1', label: 'Class One'),
      AdminOption(id: '2', label: 'Class Five'),
    ];
  }

  @override
  Future<AdminStudentPage> getStudents({
    String? search,
    String? classId,
    String status = 'current',
    int page = 1,
  }) async {
    requests.add({
      'search': search,
      'classId': classId,
      'status': status,
      'page': page,
    });
    return AdminStudentPage(page: page, total: 1, items: [student]);
  }

  @override
  Future<AdminStudent> getStudent(String id) async => student;

  @override
  Future<AdminFormOptions> getStudentCreateOptions() async => options;

  @override
  Future<AdminFormOptions> getStudentEditOptions(String id) async => options;

  @override
  Future<AdminAdmissionPage> getAdmissions({int page = 1}) async {
    return AdminAdmissionPage(page: page, total: 1, items: [admission]);
  }

  @override
  Future<AdminAdmission> getAdmission(String id) async => admission;

  @override
  Future<AdminFormOptions> getAdmissionCreateOptions() async => options;

  @override
  Future<AdminFormOptions> getAdmissionEditOptions(String id) async => options;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    return super.noSuchMethod(invocation);
  }
}

class _StubParentsService implements AdminParentsService {
  final AdminParent parent = const AdminParent(
    id: '1',
    fatherName: 'Karim',
    phone: '01700000000',
    email: 'karim@example.com',
    address: 'Dhaka',
    children: [
      AdminParentChild(
        id: '1',
        name: 'Rahim',
        className: 'Class One',
        rollNo: '7',
      ),
    ],
  );

  @override
  Future<AdminParentPage> getParents({int page = 1}) async {
    return AdminParentPage(page: page, total: 1, items: [parent]);
  }

  @override
  Future<AdminParent> getParent(String id) async => parent;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    return super.noSuchMethod(invocation);
  }
}

AdminSession _adminSession() {
  return const AdminSession(
    user: AdminUser(
      id: '1',
      name: 'School Manager',
      email: 'manager@example.com',
      roles: ['school-admin'],
    ),
    school: AdminSchool(id: '1', name: 'Demo School', isActive: true),
    features: {'Parent management'},
    menu: [
      AdminMenuItem(
        type: 'link',
        label: 'Students',
        apiPath: '/api/v1/admin/students',
      ),
      AdminMenuItem(
        type: 'link',
        label: 'Admissions',
        apiPath: '/api/v1/admin/admissions',
      ),
      AdminMenuItem(
        type: 'link',
        label: 'Parents',
        apiPath: '/api/v1/admin/parents',
      ),
    ],
  );
}

AdminSession _restrictedStudentViewer() {
  return const AdminSession(
    user: AdminUser(id: '2', name: 'Assistant'),
    school: AdminSchool(id: '1', name: 'Demo School', isActive: true),
    access: AdminAccess(
      role: 'Assistant',
      permissions: {
        'students': {'view'},
      },
    ),
    menu: [
      AdminMenuItem(
        type: 'link',
        label: 'Students',
        apiPath: '/api/v1/admin/students',
      ),
      AdminMenuItem(
        type: 'link',
        label: 'Admissions',
        apiPath: '/api/v1/admin/admissions',
      ),
      AdminMenuItem(
        type: 'link',
        label: 'Parents',
        apiPath: '/api/v1/admin/parents',
      ),
    ],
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

Future<void> _chooseSection(WidgetTester tester, String section) async {
  await tester.tap(find.byKey(const ValueKey('admin_students_filter_button')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(ValueKey('admin_filter_section_$section')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('admin_apply_filters_button')));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('students screen shows students, admissions, and parents', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final students = _StubStudentsService();
    final parents = _StubParentsService();
    await tester.pumpWidget(
      _app(
        AdminStudentsScreen(
          session: _adminSession(),
          studentsService: students,
          parentsService: parents,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('admin_student_1')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('admin_admit_student_button')),
      findsOneWidget,
    );
    expect(find.text('Rahim'), findsWidgets);

    await _chooseSection(tester, 'admissions');
    expect(find.byKey(const ValueKey('admin_admission_21')), findsOneWidget);

    await _chooseSection(tester, 'parents');
    expect(find.byKey(const ValueKey('admin_parent_1')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('admin_add_parent_button')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('admin_add_parent_button')));
    await tester.pumpAndSettle();
    expect(find.text('Add parent'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('admin_parent_1')));
    await tester.pumpAndSettle();
    expect(find.text('Parent profile'), findsWidgets);
    expect(find.text('Karim'), findsWidgets);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await _chooseSection(tester, 'students');
    await tester.tap(find.byKey(const ValueKey('admin_student_1')));
    await tester.pumpAndSettle();

    expect(find.text('Student profile'), findsWidgets);
    expect(find.text('Rahim'), findsWidgets);

    await tester.tap(find.byTooltip('Edit student'));
    await tester.pumpAndSettle();
    expect(find.text('Edit student'), findsOneWidget);
  });

  testWidgets(
    'students screen opens the requested section on the first frame',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _app(
          AdminStudentsScreen(
            session: _adminSession(),
            studentsService: _StubStudentsService(),
            parentsService: _StubParentsService(),
            navigationRequest: const AdminNavigationRequest(
              tab: 'students',
              section: 'admissions',
              sequence: 1,
            ),
          ),
        ),
      );

      expect(find.byKey(const ValueKey('admin_student_1')), findsNothing);
      expect(
        find.byKey(const ValueKey('admin_admit_student_button')),
        findsNothing,
      );
    },
  );

  testWidgets('view-only staff cannot create or edit students or parents', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _app(
        AdminStudentsScreen(
          session: _restrictedStudentViewer(),
          studentsService: _StubStudentsService(),
          parentsService: _StubParentsService(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('admin_student_1')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('admin_admit_student_button')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('admin_students_filter_button')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const ValueKey('admin_students_filter_button')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('admin_filter_section_parents')),
      findsNothing,
    );
    await tester.tap(
      find.byKey(const ValueKey('admin_filter_section_admissions')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('admin_apply_filters_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('admin_admission_21')), findsOneWidget);
  });

  testWidgets('student filters apply from the bottom sheet', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final students = _StubStudentsService();
    await tester.pumpWidget(
      _app(
        AdminStudentsScreen(
          session: _adminSession(),
          studentsService: students,
          parentsService: _StubParentsService(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey('admin_students_filter_button')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('admin_filter_status_left')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('admin_apply_filters_button')));
    await tester.pumpAndSettle();

    // The Left filter also reads the Current list to include students who
    // have a leaving date, so the last request can use status current.
    expect(
      students.requests.any((request) => request['status'] == 'left'),
      isTrue,
    );
  });

  testWidgets('admission create form loads options and adds fee lines', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _app(
        AdminAdmissionFormScreen(
          session: _adminSession(),
          service: _StubStudentsService(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('admin_save_admission')), findsOneWidget);
    expect(find.byKey(const ValueKey('admin_add_fee_line')), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('admin_add_fee_line')),
    );
    await tester.tap(find.byKey(const ValueKey('admin_add_fee_line')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('admin_fee_type_0')), findsOneWidget);
    expect(find.byKey(const ValueKey('admin_fee_amount_0')), findsOneWidget);
  });

  testWidgets('parent create form renders required identity fields', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _app(
        AdminParentFormScreen(
          session: _adminSession(),
          service: _StubParentsService(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Add parent'), findsOneWidget);
    expect(find.text("Father's name"), findsOneWidget);
    expect(find.text('Parent phone'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
  });
}
