import 'dart:collection';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pathshala_bondhu/app/theme/app_theme.dart';
import 'package:pathshala_bondhu/app/theme/providers/auth_provider.dart';
import 'package:pathshala_bondhu/core/network/api_exception.dart';
import 'package:pathshala_bondhu/features/auth/data/models/parent_models.dart';
import 'package:pathshala_bondhu/features/auth/data/services/auth_service.dart';
import 'package:pathshala_bondhu/features/auth/presentation/pages/login_screen.dart';
import 'package:pathshala_bondhu/shared/localization/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ScriptedParentAuthService extends AuthService {
  _ScriptedParentAuthService() : super(dio: Dio());

  final Queue<Object> results = Queue<Object>();
  final List<Map<String, String>> calls = [];

  @override
  Future<ParentLoginResponse> parentLogin({
    required String phone,
    required String password,
    String? parentId,
    String? deviceId,
  }) async {
    calls.add({
      'phone': phone,
      'password': password,
      if (parentId != null) 'parent_id': parentId,
    });
    final next = results.removeFirst();
    if (next is! ParentLoginResponse) throw next;
    return next;
  }
}

ParentLoginResponse _parentResponse() {
  return ParentLoginResponse(
    token: 'parent-token',
    parent: ParentUser(
      id: 31,
      parentUniqueId: '11110001',
      fatherName: 'Karim Rahman',
      parentPhone: '01711000000',
      createdAt: '2026-01-01',
      updatedAt: '2026-01-01',
    ),
  );
}

Future<void> _pumpLogin(
  WidgetTester tester,
  _ScriptedParentAuthService service,
) async {
  tester.view.physicalSize = const Size(375, 812);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final prefs = await SharedPreferences.getInstance();
  final auth = AuthProvider(
    prefs,
    authService: service,
    deviceTokenProvider: () async => null,
  );
  await auth.authReady;

  final router = GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const Scaffold(body: Text('Parent Home')),
      ),
    ],
  );

  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: auth,
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) => MaterialApp.router(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          theme: AppTheme.lightTheme(const Locale('en')),
          routerConfig: router,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _submitCredentials(WidgetTester tester) async {
  final fields = find.byType(TextFormField);
  expect(fields, findsNWidgets(2));
  await tester.enterText(fields.at(0), '01711000000');
  await tester.enterText(fields.at(1), '12345678');
  await tester.tap(find.text('Sign in'));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('parent signs in with phone and picks an account on 409', (
    tester,
  ) async {
    final service = _ScriptedParentAuthService()
      ..results.addAll([
        const ParentLoginAmbiguousException(
          message: 'This number has more than one account. Choose one.',
          accounts: [
            ParentLoginAccount(
              parentId: '11110001',
              school: 'School A',
              students: ['Rahim'],
            ),
            ParentLoginAccount(
              parentId: '22220002',
              school: 'School B',
              students: ['Karim'],
            ),
          ],
        ),
        _parentResponse(),
      ]);

    await _pumpLogin(tester, service);

    expect(find.text('Phone Number'), findsOneWidget);
    expect(find.text('Parent ID'), findsNothing);

    await _submitCredentials(tester);

    expect(find.text('Choose an account'), findsOneWidget);
    expect(find.text('School A'), findsOneWidget);
    expect(find.text('Rahim'), findsOneWidget);
    expect(find.text('School B'), findsOneWidget);
    expect(find.text('Karim'), findsOneWidget);

    await tester.tap(find.text('School A'));
    await tester.pumpAndSettle();

    expect(find.text('Parent Home'), findsOneWidget);
    expect(service.calls, hasLength(2));
    expect(service.calls.first['phone'], '01711000000');
    expect(service.calls.first.containsKey('parent_id'), isFalse);
    expect(service.calls.last['parent_id'], '11110001');
  });

  testWidgets('cancelling the account picker stays on the login screen', (
    tester,
  ) async {
    final service = _ScriptedParentAuthService()
      ..results.add(
        const ParentLoginAmbiguousException(
          message: 'This number has more than one account. Choose one.',
          accounts: [
            ParentLoginAccount(
              parentId: '11110001',
              school: 'School A',
              students: ['Rahim'],
            ),
          ],
        ),
      );

    await _pumpLogin(tester, service);
    await _submitCredentials(tester);

    expect(find.text('Choose an account'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('Choose an account'), findsNothing);
    expect(find.text('Phone Number'), findsOneWidget);
    expect(service.calls, hasLength(1));
  });

  testWidgets('wrong phone or password shows a localized error', (
    tester,
  ) async {
    final service = _ScriptedParentAuthService()
      ..results.add(
        const ApiException(
          kind: ApiErrorKind.unauthorized,
          statusCode: 401,
          message: 'Unauthorized',
        ),
      );

    await _pumpLogin(tester, service);
    await _submitCredentials(tester);

    expect(find.text('Could not sign in'), findsOneWidget);
    expect(find.text('Invalid phone number or password.'), findsOneWidget);
  });

  testWidgets('rate limit shows a localized retry message', (tester) async {
    final service = _ScriptedParentAuthService()
      ..results.add(
        const ApiException(
          kind: ApiErrorKind.badRequest,
          statusCode: 429,
          message: 'Too Many Attempts.',
        ),
      );

    await _pumpLogin(tester, service);
    await _submitCredentials(tester);

    expect(
      find.text('Too many attempts. Please wait a moment and try again.'),
      findsOneWidget,
    );
  });

  testWidgets('server field errors show inline and allow resubmission', (
    tester,
  ) async {
    final service = _ScriptedParentAuthService()
      ..results.addAll([
        const ApiException(
          kind: ApiErrorKind.validation,
          statusCode: 422,
          message: 'Please check the highlighted fields.',
          fieldErrors: {
            'phone': ['Enter a valid phone number'],
          },
        ),
        _parentResponse(),
      ]);

    await _pumpLogin(tester, service);
    await _submitCredentials(tester);

    expect(find.text('Enter a valid phone number'), findsOneWidget);
    expect(find.text('Could not sign in'), findsNothing);

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Parent Home'), findsOneWidget);
    expect(service.calls, hasLength(2));
  });
}
