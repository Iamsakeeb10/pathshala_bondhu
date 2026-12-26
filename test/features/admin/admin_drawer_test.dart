import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/app/providers/language_provider.dart';
import 'package:pathshala_bondhu/app/theme/app_theme.dart';
import 'package:pathshala_bondhu/app/theme/providers/auth_provider.dart';
import 'package:pathshala_bondhu/app/theme/providers/theme_provider.dart';
import 'package:pathshala_bondhu/core/network/api_exception.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_auth_service.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_dashboard_service.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_auth_result.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_dashboard.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_profile.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_session.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_shell_screen.dart';
import 'package:pathshala_bondhu/features/admin/providers/admin_dashboard_provider.dart';
import 'package:pathshala_bondhu/features/admin/providers/admin_session_provider.dart';
import 'package:pathshala_bondhu/features/admin/utils/admin_drawer_menu.dart';
import 'package:pathshala_bondhu/features/admin/utils/admin_navigation.dart';
import 'package:pathshala_bondhu/shared/localization/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeDashboardService implements AdminDashboardService {
  Object? dashboardError;

  @override
  Future<AdminDashboard> getDashboard({bool refresh = false}) async {
    final error = dashboardError;
    if (error != null) throw error;
    return const AdminDashboard(activeStudents: 20);
  }

  @override
  Future<int?> getStudentAttendanceCount() async => null;

  @override
  Future<int?> getTeacherAttendanceCount() async => null;

  @override
  Future<int?> getPendingLeavesCount() async => null;

  @override
  Future<AdminDuesSummary> getUnpaidFeesSummary() async {
    return const AdminDuesSummary();
  }
}

class _FakeAdminAuthService implements AdminAuthService {
  AdminSession? session;

  @override
  Future<AdminProfile> getProfile() async => const AdminProfile();

  @override
  Future<AdminProfile> updateProfile({
    required String name,
    required String email,
  }) async => AdminProfile(name: name, email: email);

  @override
  Future<String?> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async => null;

  @override
  Future<AdminSession> getMe() async => session!;

  @override
  Future<AdminLoginResult> login({
    required String email,
    required String password,
    String? deviceId,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<void> logout() async {}

  @override
  Future<AdminDeviceTokenResult> registerDeviceToken(String deviceId) {
    throw UnimplementedError();
  }
}

const _features = {
  'student_attendance',
  'teacher_attendance',
  'fee_collection',
  'expenses_finance',
  'leave_management',
  'sms_notifications',
  'parent_management',
  'Employees',
  'Exams & grading',
  'Class routine',
  'Class diary',
  'smart_attendance',
  'question_bank',
};

AdminMenuItem _link(
  String label,
  String path, {
  List<AdminMenuItem> children = const [],
}) {
  return AdminMenuItem(
    type: 'link',
    label: label,
    apiPath: path,
    children: children,
  );
}

AdminSession _session({
  List<AdminMenuItem>? menu,
  AdminAccess? access,
  Set<String> features = _features,
}) {
  return AdminSession(
    user: const AdminUser(
      id: '1',
      name: 'School Manager',
      email: 'manager@example.com',
      roles: ['school-admin'],
    ),
    school: const AdminSchool(id: '1', name: 'Demo School', isActive: true),
    features: features,
    access: access,
    menu:
        menu ??
        [
          _link('Dashboard', '/api/v1/admin/dashboard'),
          _link('Classes', '/api/v1/admin/classes'),
          _link('Students', '/api/v1/admin/students'),
          _link('Teachers', '/api/v1/admin/teachers'),
          _link('Student attendance', '/api/v1/admin/student-attendance'),
          _link('Teacher attendance', '/api/v1/admin/teacher-attendance'),
          _link('Leaves', '/api/v1/admin/leaves'),
          _link('Monthly fees', '/api/v1/admin/monthly-fees'),
          _link('Notifications', '/api/v1/admin/notifications'),
          _link('Exams', '/api/v1/admin/exams'),
          _link('Online Exams', '/api/v1/admin/online-exams'),
          _link('Question Papers', '/api/v1/admin/question-papers'),
          _link('Transfer Certificates', '/api/v1/admin/transfer-certificates'),
        ],
  );
}

List<AdminHomeDestination> _destinations(List<AdminDrawerNode> nodes) {
  final result = <AdminHomeDestination>[];
  void visit(AdminDrawerNode node) {
    if (node.destination != null) result.add(node.destination!);
    for (final child in node.children) {
      visit(child);
    }
  }

  for (final node in nodes) {
    visit(node);
  }
  return result;
}

Future<AuthProvider> _authProvider(_FakeAdminAuthService fake) async {
  final prefs = await SharedPreferences.getInstance();
  final auth = AuthProvider(
    prefs,
    adminAuthService: fake,
    deviceTokenProvider: () async => null,
  );
  await auth.authReady;
  return auth;
}

Widget _app({
  required AuthProvider auth,
  required AdminSessionProvider admin,
  required AdminDashboardProvider dashboard,
  Locale locale = const Locale('en'),
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: auth),
      ChangeNotifierProvider.value(value: admin),
      ChangeNotifierProvider.value(value: dashboard),
      ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ChangeNotifierProvider(create: (_) => ThemeProvider()),
    ],
    child: ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) => MaterialApp(
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        theme: AppTheme.lightTheme(const Locale('en')),
        home: const AdminShellScreen(),
      ),
    ),
  );
}

Future<void> _pumpShell(
  WidgetTester tester,
  AdminSession session, {
  Object? dashboardError,
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = const Size(430, 932);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final fake = _FakeAdminAuthService()..session = session;
  final auth = await _authProvider(fake);
  final admin = AdminSessionProvider(authService: fake);
  await admin.applySession(session);
  final dashboard = AdminDashboardProvider(
    service: _FakeDashboardService()..dashboardError = dashboardError,
  );
  await tester.pumpWidget(
    _app(auth: auth, admin: admin, dashboard: dashboard, locale: locale),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

Future<void> _openDrawer(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Open menu').first);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'auth_token': 'admin-token',
      'user_role': 'admin',
      'user_id': '1',
      'user_name': 'School Manager',
      'user_email': 'manager@example.com',
    });
  });

  group('drawer menu', () {
    test('groups follow the planned order and attendance comes first', () {
      final nodes = buildAdminDrawerMenu(_session());
      final groups = nodes.map((node) => node.group).toList();
      expect(groups, [
        AdminDrawerGroup.daily,
        AdminDrawerGroup.people,
        AdminDrawerGroup.fees,
        AdminDrawerGroup.academics,
        AdminDrawerGroup.communication,
      ]);

      final daily = nodes.first;
      expect(daily.labelKey, 'admin_drawer_daily');
      expect(daily.children.first.labelKey, 'attendance');
      expect(daily.children.first.children.map((child) => child.destination), [
        AdminHomeDestination.studentAttendance,
        AdminHomeDestination.teacherAttendance,
      ]);
    });

    test('drawer rows use unique icons', () {
      final nodes = buildAdminDrawerMenu(
        _session(
          menu: [
            _link('Dashboard', '/api/v1/admin/dashboard'),
            AdminMenuItem(
              type: 'group',
              label: 'Student',
              children: [
                _link('All Students', '/api/v1/admin/students'),
                _link('Admissions', '/api/v1/admin/admissions'),
                _link('Parents', '/api/v1/admin/parents'),
              ],
            ),
            _link('Teachers', '/api/v1/admin/teachers'),
            _link('Employees', '/api/v1/admin/employees'),
            _link('Student attendance', '/api/v1/admin/student-attendance'),
            _link('Teacher attendance', '/api/v1/admin/teacher-attendance'),
            _link('Monthly fees', '/api/v1/admin/monthly-fees'),
            _link('Unpaid fees', '/api/v1/admin/monthly-fees/unpaid'),
            _link('Fee types', '/api/v1/admin/fee-types'),
            _link('Other fees', '/api/v1/admin/fee-collections'),
            _link('Class fees', '/api/v1/admin/monthly-fee-amounts'),
            _link('Class Routines', '/api/v1/admin/routines/class'),
            _link('Exam Routines', '/api/v1/admin/routines/exam'),
            _link('Notifications', '/api/v1/admin/notifications'),
            _link('Sent history', '/api/v1/admin/notifications/history'),
            _link('Inbox', '/api/v1/notifications'),
            _link('Exams', '/api/v1/admin/exams'),
            _link('Classes', '/api/v1/admin/classes'),
          ],
        ),
      );

      final icons = <IconData>[
        Icons.home_outlined,
        Icons.person_outline,
        Icons.logout_rounded,
      ];
      void visit(AdminDrawerNode node) {
        icons.add(node.icon);
        node.children.forEach(visit);
      }

      nodes.forEach(visit);
      expect(icons.toSet(), hasLength(icons.length));
    });

    test('hides dashboard, postponed entries, and duplicate destinations', () {
      final nodes = buildAdminDrawerMenu(
        _session(
          menu: [
            _link('Dashboard', '/api/v1/admin/dashboard'),
            _link('Students', '/api/v1/admin/students'),
            _link('Students again', '/api/v1/admin/students'),
            _link('Online Exams', '/api/v1/admin/online-exams'),
            _link('Question Papers', '/api/v1/admin/question-papers'),
            _link(
              'Transfer Certificates',
              '/api/v1/admin/transfer-certificates',
            ),
            _link('Teachers', '/api/v1/admin/teachers'),
          ],
        ),
      );
      final destinations = _destinations(nodes);
      expect(
        destinations.where((item) => item == AdminHomeDestination.students),
        hasLength(1),
      );
      final labels = <String>[];
      void labelsOf(AdminDrawerNode node) {
        if (node.label != null) labels.add(node.label!);
        node.children.forEach(labelsOf);
      }

      nodes.forEach(labelsOf);
      expect(labels, isNot(contains('Dashboard')));
      expect(labels, isNot(contains('Online Exams')));
      expect(labels, isNot(contains('Question Papers')));
      expect(labels, isNot(contains('Transfer Certificates')));
      expect(labels, isNot(contains('Students again')));
    });

    test('keeps nested server groups', () {
      final nodes = buildAdminDrawerMenu(
        _session(
          menu: [
            AdminMenuItem(
              type: 'group',
              label: 'Academic setup',
              children: [
                _link('Exams', '/api/v1/admin/exams'),
                _link('Class Routines', '/api/v1/admin/routines/class'),
                _link(
                  'Question bank',
                  '/api/v1/admin/questions',
                  children: [
                    _link('Question list', '/api/v1/admin/questions/list'),
                  ],
                ),
              ],
            ),
          ],
        ),
      );
      final academics = nodes.firstWhere(
        (node) => node.group == AdminDrawerGroup.academics,
      );
      final nested = academics.children.firstWhere(
        (node) => node.label == 'Academic setup',
      );
      expect(nested.children, isNotEmpty);
      expect(nested.labelKey, 'admin_drawer_academic_setup');
      expect(
        _destinations([nested]),
        containsAll([
          AdminHomeDestination.exams,
          AdminHomeDestination.routines,
          AdminHomeDestination.questions,
        ]),
      );
    });

    test(
      'nested academic group keeps its own label when the API repeats Academics',
      () {
        final nodes = buildAdminDrawerMenu(
          _session(
            menu: [
              AdminMenuItem(
                type: 'group',
                label: 'একাডেমিক',
                children: [
                  _link('পরীক্ষা', '/api/v1/admin/exams'),
                  _link('ক্লাস রুটিন', '/api/v1/admin/routines/class'),
                ],
              ),
            ],
          ),
        );
        final academics = nodes.firstWhere(
          (node) => node.group == AdminDrawerGroup.academics,
        );
        expect(academics.labelKey, 'admin_drawer_academics');
        final nested = academics.children.firstWhere(
          (node) => node.label == 'একাডেমিক',
        );
        expect(nested.labelKey, 'admin_drawer_academic_setup');
      },
    );

    test('a group with one visible child becomes a single row', () {
      final nodes = buildAdminDrawerMenu(
        _session(
          features: const {'leave_management'},
          menu: [
            AdminMenuItem(
              type: 'group',
              label: 'Leave group',
              children: [_link('Leaves', '/api/v1/admin/leaves')],
            ),
          ],
          access: const AdminAccess(
            role: 'Office assistant',
            permissions: {
              'leave_management': {'view'},
            },
            seeFinance: false,
          ),
        ),
      );
      expect(nodes, hasLength(1));
      expect(nodes.single.isExpandable, isFalse);
      expect(nodes.single.destination, AdminHomeDestination.leaves);
    });

    test('staff permissions hide modules the user cannot open', () {
      final nodes = buildAdminDrawerMenu(
        _session(
          access: const AdminAccess(
            role: 'Office assistant',
            permissions: {
              'students': {'view'},
            },
            seeFinance: false,
            deniedRoutes: ['/api/v1/admin/teachers'],
          ),
        ),
      );
      final destinations = _destinations(nodes);
      expect(destinations, contains(AdminHomeDestination.students));
      expect(destinations, isNot(contains(AdminHomeDestination.teachers)));
      expect(destinations, isNot(contains(AdminHomeDestination.monthlyFees)));
      expect(destinations, isNot(contains(AdminHomeDestination.leaves)));
    });
  });

  group('drawer widget', () {
    testWidgets('hamburger opens nested groups that expand and collapse', (
      tester,
    ) async {
      await _pumpShell(tester, _session());
      expect(find.text('Your modules'), findsNothing);
      expect(find.byTooltip('Open menu'), findsWidgets);

      await _openDrawer(tester);
      expect(find.text('Daily work'), findsOneWidget);
      expect(find.text('People'), findsOneWidget);
      expect(find.text('Fees and money'), findsOneWidget);
      expect(find.text('Academics'), findsOneWidget);
      expect(find.text('Communication'), findsOneWidget);
      expect(find.text('Demo School'), findsWidgets);
      expect(find.text('Logout'), findsOneWidget);

      final dailyTop = tester.getTopLeft(find.text('Daily work')).dy;
      final peopleTop = tester.getTopLeft(find.text('People')).dy;
      expect(dailyTop, lessThan(peopleTop));

      expect(find.text('Attendance'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is CustomPaint &&
              widget.painter.runtimeType.toString() == '_TreeConnectorPainter',
        ),
        findsWidgets,
      );
      expect(find.byIcon(Icons.keyboard_arrow_up_rounded), findsWidgets);
      final drawerStudents = find.descendant(
        of: find.byType(Drawer),
        matching: find.text('Students'),
      );
      expect(drawerStudents, findsNothing);

      await tester.tap(find.text('People'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(drawerStudents, findsOneWidget);
      expect(find.text('Attendance'), findsNothing);

      await tester.tap(find.text('People'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(drawerStudents, findsNothing);
    });

    testWidgets('choosing a drawer item closes the drawer and opens it', (
      tester,
    ) async {
      await _pumpShell(tester, _session());
      await _openDrawer(tester);
      await tester.tap(find.text('People'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.tap(
        find.descendant(
          of: find.byType(Drawer),
          matching: find.text('Students'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text('Daily work'), findsNothing);
      expect(find.text('People'), findsNothing);
    });

    testWidgets('English drawer localizes Bangla API labels', (tester) async {
      await _pumpShell(
        tester,
        _session(
          menu: [
            _link('শিক্ষার্থী', '/api/v1/admin/students'),
            _link('শিক্ষক', '/api/v1/admin/teachers'),
          ],
        ),
      );
      await tester.tap(find.byTooltip('Open menu').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      await tester.tap(find.text('People'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      final drawer = find.byType(Drawer);
      expect(
        find.descendant(of: drawer, matching: find.text('Students')),
        findsWidgets,
      );
      expect(
        find.descendant(of: drawer, matching: find.text('শিক্ষার্থী')),
        findsNothing,
      );
    });

    testWidgets('English drawer localizes nested Bangla group labels', (
      tester,
    ) async {
      await _pumpShell(
        tester,
        _session(
          menu: [
            AdminMenuItem(
              type: 'group',
              label: 'একাডেমিক সেটআপ',
              children: [
                _link('পরীক্ষা', '/api/v1/admin/exams'),
                _link('ক্লাস রুটিন', '/api/v1/admin/routines/class'),
              ],
            ),
          ],
        ),
      );
      await tester.tap(find.byTooltip('Open menu').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      await tester.tap(find.text('Academics'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      final drawer = find.byType(Drawer);
      expect(
        find.descendant(of: drawer, matching: find.text('Academics')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: drawer, matching: find.text('Academic setup')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: drawer, matching: find.text('একাডেমিক সেটআপ')),
        findsNothing,
      );
    });

    testWidgets('Bangla drawer keeps nested server Bangla labels', (
      tester,
    ) async {
      await _pumpShell(
        tester,
        _session(
          menu: [
            AdminMenuItem(
              type: 'group',
              label: 'একাডেমিক',
              children: [
                _link('পরীক্ষা', '/api/v1/admin/exams'),
                _link('ক্লাস রুটিন', '/api/v1/admin/routines/class'),
              ],
            ),
          ],
        ),
        locale: const Locale('bn'),
      );
      await tester.tap(find.byTooltip('মেনু খুলুন').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      await tester.tap(find.text('একাডেমিক'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      final drawer = find.byType(Drawer);
      expect(
        find.descendant(of: drawer, matching: find.text('একাডেমিক')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: drawer, matching: find.text('একাডেমিক সেটআপ')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: drawer, matching: find.text('Academic setup')),
        findsNothing,
      );
    });

    testWidgets('Bangla drawer uses localized labels for known modules', (
      tester,
    ) async {
      await _pumpShell(tester, _session(), locale: const Locale('bn'));
      await tester.tap(find.byTooltip('মেনু খুলুন').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      await tester.tap(find.text('সদস্য'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      final drawer = find.byType(Drawer);
      expect(
        find.descendant(of: drawer, matching: find.text('শিক্ষার্থী')),
        findsWidgets,
      );
      expect(
        find.descendant(of: drawer, matching: find.text('Students')),
        findsNothing,
      );
    });

    testWidgets('system back closes an open drawer', (tester) async {
      await _pumpShell(tester, _session());
      await _openDrawer(tester);
      expect(find.text('Daily work'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Daily work'), findsNothing);
    });

    testWidgets('staff with a forbidden dashboard still sees drawer modules', (
      tester,
    ) async {
      await _pumpShell(
        tester,
        _session(
          access: const AdminAccess(
            role: 'Office assistant',
            permissions: {
              'students': {'view'},
              'student_attendance': {'view'},
            },
            seeFinance: false,
          ),
        ),
        dashboardError: const ApiException(
          kind: ApiErrorKind.forbidden,
          message: 'Dashboard is not available for this staff account.',
        ),
      );

      expect(find.text('Access denied'), findsNothing);
      await _openDrawer(tester);
      expect(find.text('Access denied'), findsNothing);
      expect(find.text('Student attendance'), findsWidgets);
      expect(find.text('Teachers'), findsNothing);
      expect(find.text('Online Exams'), findsNothing);
    });
  });
}
