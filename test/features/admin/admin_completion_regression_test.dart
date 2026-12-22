import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/app/theme/app_theme.dart';
import 'package:pathshala_bondhu/core/network/api_exception.dart';
import 'package:pathshala_bondhu/core/network/api_interceptor.dart';
import 'package:pathshala_bondhu/core/network/token_storage.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_api_helper.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_auth_service.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_dashboard_service.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_fees_service.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_students_service.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_fees.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_form_models.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_parent.dart';
import 'package:pathshala_bondhu/app/providers/language_provider.dart';
import 'package:pathshala_bondhu/app/theme/providers/theme_provider.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_session.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_student.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_admission_receipt_screen.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_fee_collect_screen.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_profile_screen.dart';
import 'package:pathshala_bondhu/features/admin/providers/admin_session_provider.dart';
import 'package:pathshala_bondhu/features/admin/utils/admin_access_policy.dart';
import 'package:pathshala_bondhu/features/admin/utils/admin_module_access.dart';
import 'package:pathshala_bondhu/shared/localization/app_localizations.dart';
import 'package:pathshala_bondhu/shared/utils/app_colors.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StubResponse {
  const _StubResponse(this.statusCode, this.data);

  final int statusCode;
  final dynamic data;
}

class _RouteAdapter implements HttpClientAdapter {
  _RouteAdapter(this.handler);

  final _StubResponse Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final response = handler(options);
    return ResponseBody.fromString(
      jsonEncode(response.data),
      response.statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _DelayedRouteAdapter extends _RouteAdapter {
  _DelayedRouteAdapter(super.handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path.contains('student-report') ||
        options.path.endsWith('/students/39')) {
      await Future<void>.delayed(const Duration(seconds: 2));
    }
    return super.fetch(options, requestStream, cancelFuture);
  }
}

Dio _dio(_RouteAdapter adapter, {bool language = false}) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'));
  dio.httpClientAdapter = adapter;
  if (language) dio.interceptors.add(ApiInterceptor());
  return dio;
}

Map<String, dynamic> _sessionData() => {
  'user': {
    'id': 1,
    'name': 'School Manager',
    'email': 'manager@example.com',
    'roles': ['school-admin'],
  },
  'school': {'id': 1, 'name': 'Demo School', 'is_active': true},
  'features': ['Fee collection', 'Parent management'],
  'access': null,
  'menu': [],
};

AdminSession _session({
  AdminAccess? access,
  Set<String> features = const {
    'Fee collection',
    'Expenses & finance',
    'Parent management',
    'Students & admissions',
  },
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
  );
}

Widget _app(
  Widget home, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  List<ChangeNotifierProvider> providers = const [],
}) {
  final app = ScreenUtilInit(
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
      theme: AppTheme.lightTheme(locale),
      darkTheme: AppTheme.darkTheme(locale),
      themeMode: themeMode,
      home: home,
    ),
  );
  if (providers.isEmpty) return app;
  return MultiProvider(providers: providers, child: app);
}

void _viewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Map<String, dynamic> _monthlyFee({
  required int id,
  required String month,
  String status = 'pending',
}) {
  return {
    'id': id,
    'student_id': 1,
    'student_name': 'Rahim',
    'class_id': 3,
    'class_name': 'Class Three',
    'month': month,
    'payment_year': 2026,
    'amount': 1200,
    'discount': 0,
    'status': status,
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('login with only a token loads the session from admin me', () async {
    final adapter = _RouteAdapter((options) {
      if (options.path.endsWith('/admin/login')) {
        return const _StubResponse(200, {
          'success': true,
          'data': {'token': 'token-only'},
        });
      }
      return _StubResponse(200, {'success': true, 'data': _sessionData()});
    });
    final service = AdminAuthService(dio: _dio(adapter), retryDelays: const []);

    final result = await service.login(
      email: 'manager@example.com',
      password: 'secret',
    );

    expect(result.token, 'token-only');
    expect(result.session.user.name, 'School Manager');
    expect(adapter.requests.map((request) => request.path), [
      '/admin/login',
      '/admin/me',
    ]);
    expect(await TokenStorage.getToken(), 'token-only');
  });

  test('login without a token is rejected', () async {
    final adapter = _RouteAdapter(
      (_) => _StubResponse(200, {'success': true, 'data': _sessionData()}),
    );
    final service = AdminAuthService(dio: _dio(adapter), retryDelays: const []);

    await expectLater(
      service.login(email: 'manager@example.com', password: 'secret'),
      throwsA(isA<ApiException>()),
    );
    expect(adapter.requests, hasLength(1));
  });

  test('session start registers the device token once', () async {
    final adapter = _RouteAdapter(
      (_) => const _StubResponse(200, {'success': true}),
    );
    final auth = AdminAuthService(dio: _dio(adapter), retryDelays: const []);
    final provider = AdminSessionProvider(
      authService: auth,
      deviceTokenLoader: () async => 'fcm-token',
      listenForTokenRefresh: false,
    );
    addTearDown(provider.dispose);

    await provider.applySession(AdminSession.tryParse(_sessionData())!);
    await Future.wait([provider.syncDeviceToken(), provider.syncDeviceToken()]);

    final registrations = adapter.requests
        .where((request) => request.path.endsWith('/admin/device-token'))
        .toList();
    expect(registrations, hasLength(1));
    expect(registrations.single.data, {'device_id': 'fcm-token'});
  });

  test('profile endpoints use the documented methods', () async {
    final adapter = _RouteAdapter((options) {
      if (options.path.endsWith('/admin/password')) {
        return const _StubResponse(200, {
          'success': true,
          'message': 'Password updated',
        });
      }
      return const _StubResponse(200, {
        'success': true,
        'data': {'name': 'Updated Name', 'email': 'updated@example.com'},
      });
    });
    final service = AdminAuthService(dio: _dio(adapter), retryDelays: const []);

    final profile = await service.getProfile();
    final updated = await service.updateProfile(
      name: 'Updated Name',
      email: 'Updated@Example.com',
    );
    final message = await service.changePassword(
      currentPassword: 'old-pass',
      password: 'new-pass',
      passwordConfirmation: 'new-pass',
    );

    expect(profile.name, 'Updated Name');
    expect(updated.email, 'updated@example.com');
    expect(message, 'Password updated');
    expect(adapter.requests.map((request) => request.method), [
      'GET',
      'PATCH',
      'PUT',
    ]);
    expect(adapter.requests[1].data['email'], 'updated@example.com');
  });

  test('profile update accepts success responses without data', () async {
    final adapter = _RouteAdapter(
      (_) => const _StubResponse(200, {
        'success': true,
        'message': 'profile-updated',
        'redirect_to': '/api/v1/admin/profile',
      }),
    );
    final service = AdminAuthService(dio: _dio(adapter), retryDelays: const []);

    final updated = await service.updateProfile(
      name: 'Rashed Islam Rashed',
      email: 'Rashed@Example.com',
    );

    expect(updated.name, 'Rashed Islam Rashed');
    expect(updated.email, 'Rashed@Example.com');
  });

  testWidgets('profile hides edit and password actions after a 403', (
    tester,
  ) async {
    _viewport(tester);
    final adapter = _RouteAdapter(
      (_) => const _StubResponse(403, {
        'success': false,
        'message': 'Profile is unavailable.',
      }),
    );
    final provider = AdminSessionProvider(
      authService: AdminAuthService(dio: _dio(adapter), retryDelays: const []),
      deviceTokenLoader: () async => null,
      listenForTokenRefresh: false,
    );
    addTearDown(provider.dispose);
    await provider.applySession(
      _session(
        access: const AdminAccess(
          role: 'Accountant',
          permissions: {},
          seeFinance: true,
        ),
      ),
    );

    await tester.pumpWidget(
      _app(
        const AdminProfileScreen(),
        providers: [
          ChangeNotifierProvider<AdminSessionProvider>.value(value: provider),
          ChangeNotifierProvider<LanguageProvider>(
            create: (_) => LanguageProvider(),
          ),
          ChangeNotifierProvider<ThemeProvider>(create: (_) => ThemeProvider()),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Edit Profile'), findsNothing);
    expect(find.text('Change Password'), findsNothing);
    expect(find.text('Accountant'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });

  test('public student and parent IDs stay separate from database IDs', () {
    final student = AdminStudent.fromJson({
      'id': 21,
      'student_id': 61020264,
      'name': 'Amina',
    });
    final parent = AdminParent.fromJson({
      'id': 21,
      'parent_unique_id': 52320860,
      'father_name': 'Karim',
    });

    expect(student.id, '21');
    expect(student.displayId, '61020264');
    expect(parent.id, '21');
    expect(parent.displayId, '52320860');
    expect(parent.searchableText, contains('52320860'));
  });

  test('option maps use the map key as the option ID', () {
    final options = AdminOption.listFrom({'3': 'Class Three'});
    expect(options.single.id, '3');
    expect(options.single.label, 'Class Three');
  });

  test('list responses preserve sibling pagination metadata', () {
    final payload = AdminApiHelper.unwrapEnvelope({
      'success': true,
      'data': [
        {'id': 1},
      ],
      'meta': {'current_page': 1, 'last_page': 4, 'total': 37},
    });

    expect(payload, isA<Map>());
    expect((payload as Map)['meta']['total'], 37);
    final page = AdminStudentPage.fromPayload(payload);
    expect(page.total, 37);
    expect(page.hasMore, isTrue);
  });

  test('fallback dues count uses pagination total', () async {
    final adapter = _RouteAdapter(
      (_) => const _StubResponse(200, {
        'success': true,
        'data': [
          {'id': 1, 'amount': 500, 'status': 'pending'},
        ],
        'meta': {'total': 14, 'current_page': 1, 'last_page': 2},
      }),
    );
    final service = AdminDashboardService(
      dio: _dio(adapter),
      retryDelays: const [],
    );

    final summary = await service.getUnpaidFeesSummary();
    expect(summary.count, 14);
  });

  test('requests send the selected language', () async {
    SharedPreferences.setMockInitialValues({'selected_language': 'en'});
    final adapter = _RouteAdapter(
      (_) => const _StubResponse(200, {'success': true, 'data': {}}),
    );
    await _dio(adapter, language: true).get('/admin/me');
    expect(adapter.requests.single.headers['Accept-Language'], 'en');

    SharedPreferences.setMockInitialValues({'selected_language': 'bn'});
    await _dio(adapter, language: true).get('/admin/me');
    expect(adapter.requests.last.headers['Accept-Language'], 'bn');
  });

  test('validation responses expose the first error for each field', () {
    final error = ApiException.fromResponse(422, {
      'message': 'Please check the highlighted fields.',
      'errors': {
        'email': ['The email has already been taken.', 'Second message'],
        'name': ['The name field is required.'],
      },
    });

    expect(error.firstFieldError('email'), 'The email has already been taken.');
    expect(error.firstFieldError('name'), 'The name field is required.');
  });

  test('parents stay hidden when the plan omits parent management', () {
    final policy = AdminAccessPolicy(
      _session(features: const {'Fee collection'}),
    );
    expect(policy.canViewParents, isFalse);
    expect(
      AdminAccessPolicy(
        _session(features: const {'Parent management'}),
      ).canViewParents,
      isTrue,
    );
    // GET /v1/admin/me returns the plan feature as `parents`.
    final liveFeatures = AdminAccessPolicy(
      _session(
        features: const {
          'student_attendance',
          'leave_management',
          'parents',
          'sms',
          'fees',
        },
      ),
    );
    expect(liveFeatures.canViewParents, isTrue);
    expect(liveFeatures.isMenuLinkAllowed('/api/v1/admin/parents'), isTrue);
    expect(canManageParents(liveFeatures, AdminAction.create), isTrue);
  });

  test('other-fee records group by student and date', () {
    final records = [
      AdminOtherFeeReceipt.fromJson({
        'id': 11,
        'student_id': 5,
        'student_name': 'Rahim',
        'date': '2026-12-20',
        'fee_type_id': 2,
        'fee_type_name': 'Exam Fee',
        'amount': 500,
      }),
      AdminOtherFeeReceipt.fromJson({
        'id': 12,
        'student_id': 5,
        'student_name': 'Rahim',
        'date': '2026-12-20T10:00:00',
        'fee_type_id': 3,
        'fee_type_name': 'Library Fee',
        'amount': 150,
      }),
      AdminOtherFeeReceipt.fromJson({
        'id': 13,
        'student_id': 6,
        'student_name': 'Karim',
        'date': '2026-12-20',
        'fee_type_id': 2,
        'fee_type_name': 'Exam Fee',
        'amount': 500,
      }),
    ];

    final grouped = AdminOtherFeeReceipt.groupByStudentAndDate(records);
    expect(grouped, hasLength(2));
    final rahim = grouped.firstWhere((item) => item.studentId == '5');
    expect(rahim.feeLines, hasLength(2));
    expect(rahim.totalAmount, 650);
    expect(rahim.recordIds, containsAll(['11', '12']));
    expect(records.first.feeLines.single.feeTypeId, '2');
  });

  test('other-fee detail reads camelCase fee items and string class', () {
    final receipt = AdminOtherFeeReceipt.fromJson({
      'data': {
        'finance': {
          'id': 15,
          'student_id': 39,
          'student': 'Mobile student 2',
          'class': 'Class Five',
          'date': '2026-12-22',
          'itemCount': 1,
          'totalAmount': 400,
          'feeItems': [
            {'fee_type': 'Session Fee', 'amount': 400},
          ],
        },
      },
    });

    expect(receipt.id, '15');
    expect(receipt.studentId, '39');
    expect(receipt.studentName, 'Mobile student 2');
    expect(receipt.className, 'Class Five');
    expect(receipt.itemCount, 1);
    expect(receipt.totalAmount, 400);
    expect(receipt.feeLines.single.feeTypeName, 'Session Fee');
    expect(receipt.feeLines.single.amount, 400);
  });

  test('other-fee detail reads a single string fee line', () {
    final receipt = AdminOtherFeeReceipt.fromJson({
      'id': 15,
      'student_id': 39,
      'student': 'Mobile student 2',
      'class_name': 'Class Five',
      'date': '2026-12-22',
      'fee_type': 'Session Fee',
      'amount': 400,
      'item_count': 1,
    });

    expect(receipt.feeLines.single.feeTypeName, 'Session Fee');
    expect(receipt.feeLines.single.amount, 400);
    expect(receipt.totalAmount, 400);
    expect(receipt.className, 'Class Five');
  });

  test('other-fee detail merge keeps list summary fields', () {
    final fallback = AdminOtherFeeReceipt.fromJson({
      'id': 15,
      'student_id': 39,
      'student': 'Mobile student 2',
      'date': '2026-12-22',
      'item_count': 1,
      'total_amount': 400,
    });
    final detail = AdminOtherFeeReceipt.fromJson({
      'finance': {
        'id': 15,
        'feeItems': [
          {'fee_type': 'Session Fee', 'amount': 400},
        ],
      },
    });

    final merged = detail.mergeFallback(fallback);
    expect(merged.studentName, 'Mobile student 2');
    expect(merged.date, '2026-12-22');
    expect(merged.totalAmount, 400);
    expect(merged.feeItemCount, 1);
    expect(merged.feeLines.single.feeTypeName, 'Session Fee');
  });

  test('fee collection options read camelCase fee items', () {
    final options = AdminFeeCollectionOptions.fromJson({
      'classes': [
        {'id': 5, 'name': 'Class Five'},
      ],
      'feeTypes': [
        {'id': 2, 'name': 'Session Fee'},
      ],
      'current': {
        'student_id': 39,
        'class_id': 5,
        'date': '2026-12-22',
        'feeItems': [
          {'fee_type': 'Session Fee', 'amount': 400},
        ],
      },
    });

    expect(options.currentValues['student_id'], 39);
    expect(options.currentFees.single.feeTypeName, 'Session Fee');
    expect(options.currentFees.single.amount, 400);
  });

  test('fee line names are not treated as fee type IDs', () {
    final line = AdminFeeLine.fromJson({
      'id': 99,
      'fee_type': 'Exam Fee',
      'amount': 100,
    });
    expect(line.feeTypeId, isNull);
    expect(line.feeTypeName, 'Exam Fee');
  });

  test('unpaid fees include later pages', () async {
    final adapter = _RouteAdapter((options) {
      final page = options.queryParameters['page'] ?? 1;
      return _StubResponse(200, {
        'success': true,
        'data': [_monthlyFee(id: page == 1 ? 1 : 2, month: 'January')],
        'meta': {'current_page': page, 'last_page': 2, 'total': 2},
      });
    });
    final service = AdminFeesService(dio: _dio(adapter), retryDelays: const []);

    final page = await service.getUnpaidFees();
    expect(page.items.map((item) => item.id), ['1', '2']);
  });

  testWidgets('admission receipt shows fee lines, notes, and sharing', (
    tester,
  ) async {
    _viewport(tester);
    final adapter = _RouteAdapter(
      (_) => const _StubResponse(200, {
        'success': true,
        'data': {
          'id': 8,
          'student_id': 21,
          'student': {'id': 21, 'name': 'Amina'},
          'admission_date': '2026-12-20',
          'notes': 'Paid at admission',
          'fee_items': [
            {'fee_type_id': 2, 'fee_type_name': 'Admission Fee', 'amount': 700},
          ],
          'total_amount': 700,
        },
      }),
    );
    final service = AdminStudentsService(
      dio: _dio(adapter),
      retryDelays: const [],
    );

    await tester.pumpWidget(
      _app(
        AdminAdmissionReceiptScreen(
          admissionId: '8',
          session: _session(
            access: const AdminAccess(
              role: 'Office assistant',
              permissions: {
                'students': {'view', 'edit'},
              },
              seeFinance: true,
            ),
          ),
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Admission receipt'), findsWidgets);
    expect(find.text('Amina'), findsOneWidget);
    expect(find.text('Admission Fee'), findsOneWidget);
    expect(find.text('৳700'), findsWidgets);
    expect(find.text('Paid at admission'), findsOneWidget);
    expect(find.text('Copy admission details'), findsOneWidget);
    expect(adapter.requests.single.path, contains('/admin/admissions/8'));
  });

  testWidgets('admission receipt hides amounts without finance visibility', (
    tester,
  ) async {
    _viewport(tester);
    final adapter = _RouteAdapter(
      (_) => const _StubResponse(200, {
        'success': true,
        'data': {
          'id': 8,
          'student': {'id': 21, 'name': 'Amina'},
          'fee_items': [
            {'fee_type_name': 'Admission Fee', 'amount': 700},
          ],
          'total_amount': 700,
        },
      }),
    );

    await tester.pumpWidget(
      _app(
        AdminAdmissionReceiptScreen(
          admissionId: '8',
          session: _session(
            access: const AdminAccess(
              role: 'Office assistant',
              permissions: {
                'students': {'view'},
              },
              seeFinance: false,
            ),
          ),
          service: AdminStudentsService(
            dio: _dio(adapter),
            retryDelays: const [],
          ),
        ),
        locale: const Locale('bn'),
        themeMode: ThemeMode.dark,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ভর্তির রসিদ'), findsWidgets);
    expect(find.text('৳700'), findsNothing);
    expect(find.text('Admission Fee'), findsNothing);
  });

  testWidgets('partial multi-month save keeps unsaved months and names them', (
    tester,
  ) async {
    _viewport(tester);
    final posted = <String>[];
    final adapter = _RouteAdapter((options) {
      final path = options.path;
      if (path.endsWith('/create') || path.contains('/monthly-fees/create')) {
        return const _StubResponse(200, {
          'success': true,
          'data': {
            'classes': {'3': 'Class Three'},
            'students': [
              {'id': 1, 'name': 'Rahim'},
            ],
          },
        });
      }
      if (path.contains('student-report')) {
        return const _StubResponse(200, {
          'success': true,
          'data': {'monthly_fees': []},
        });
      }
      if (path.contains('students-by-class')) {
        return const _StubResponse(200, {
          'success': true,
          'data': [
            {'id': 1, 'name': 'Rahim'},
          ],
        });
      }
      if (options.method == 'POST' && path.endsWith('/admin/monthly-fees')) {
        final month = (options.data as Map)['month'].toString();
        posted.add(month);
        if (month == 'February') {
          return const _StubResponse(422, {
            'message': 'February could not be saved.',
            'errors': {
              'month': ['February could not be saved.'],
            },
          });
        }
        return _StubResponse(200, {
          'success': true,
          'data': {'id': 40 + posted.length, 'monthly_fee_id': 40},
        });
      }
      return const _StubResponse(200, {
        'success': true,
        'data': {'amount': 1200},
      });
    });

    await tester.pumpWidget(
      _app(
        AdminFeeCollectScreen(
          session: _session(),
          initialClassId: '3',
          initialStudentId: '1',
          initialMonth: 'January',
          initialYear: 2026,
          service: AdminFeesService(dio: _dio(adapter), retryDelays: const []),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('February'));
    await tester.tap(find.text('March'));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -1600),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(posted, ['January', 'February']);
    expect(find.textContaining('January was saved.'), findsOneWidget);
    expect(find.textContaining('February could not be saved.'), findsOneWidget);
    expect(find.textContaining('March is still selected.'), findsOneWidget);
    final message = tester.getTopLeft(
      find.byKey(const Key('fee-partial-message')),
    );
    final months = tester.getTopLeft(
      find.byKey(const Key('fee-month-January')),
    );
    final amount = tester.getTopLeft(find.text('Amount'));
    expect(message.dy, greaterThan(months.dy));
    expect(message.dy, lessThan(amount.dy));
  });

  testWidgets('recorded months are marked and paid months cannot be selected', (
    tester,
  ) async {
    _viewport(tester);
    final posted = <Map<String, dynamic>>[];
    final adapter = _RouteAdapter((options) {
      final path = options.path;
      if (path.contains('student-report')) {
        return const _StubResponse(200, {
          'success': true,
          'data': {
            'monthly_fees': [
              {'id': 21, 'month': 'January', 'status': 'paid'},
              {'id': 22, 'month': 'February', 'status': 'pending'},
              {'id': 23, 'month': 'March', 'status': 'cancelled'},
            ],
          },
        });
      }
      if (path.contains('students-by-class')) {
        return const _StubResponse(200, {
          'success': true,
          'data': [
            {'id': 1, 'name': 'Rahim'},
          ],
        });
      }
      if (path.contains('/create')) {
        return const _StubResponse(200, {
          'success': true,
          'data': {
            'classes': [
              {'id': 3, 'name': 'Class Three'},
            ],
            'students': [
              {'id': 1, 'name': 'Rahim'},
            ],
          },
        });
      }
      if ((options.method == 'POST' || options.method == 'PUT') &&
          path.contains('/monthly-fees')) {
        posted.add({
          'method': options.method,
          'path': path,
          'data': Map<String, dynamic>.from(options.data as Map),
        });
        return const _StubResponse(200, {
          'success': true,
          'data': {'id': 22, 'monthly_fee_id': 22},
        });
      }
      return const _StubResponse(200, {
        'success': true,
        'data': {'amount': 1200},
      });
    });

    await tester.pumpWidget(
      _app(
        AdminFeeCollectScreen(
          session: _session(),
          initialClassId: '3',
          initialStudentId: '1',
          initialYear: 2026,
          service: AdminFeesService(dio: _dio(adapter), retryDelays: const []),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(const Key('fee-month-January')),
        matching: find.text('Paid'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('fee-month-February')),
        matching: find.text('Due'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('fee-month-March')),
        matching: find.text('Recorded'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('fee-month-January')));
    await tester.pump();
    expect(find.text('This month is already paid.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('fee-month-March')));
    await tester.pump();
    expect(find.text('This month already has a fee record.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('fee-month-February')));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 month selected'), findsOneWidget);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(posted, hasLength(1));
    expect(posted.single['method'], 'PUT');
    expect(posted.single['path'], '/admin/monthly-fees/22');
    expect((posted.single['data'] as Map)['month'], 'February');
  });

  testWidgets('paid month from the monthly fee list shows the paid icon', (
    tester,
  ) async {
    _viewport(tester);
    final adapter = _RouteAdapter((options) {
      final path = options.path;
      if (path.contains('student-report')) {
        return const _StubResponse(200, {
          'success': true,
          'message': null,
          'redirect_to': '/api/v1/admin/monthly-fees',
        });
      }
      if (options.method == 'GET' && path.endsWith('/admin/monthly-fees')) {
        return const _StubResponse(200, {
          'success': true,
          'data': {
            'monthlyFees': {
              'current_page': 1,
              'last_page': 1,
              'data': [
                {
                  'id': 18,
                  'student': 'Mou Rani',
                  'class': 'Class Four',
                  'month': 'December',
                  'payment_year': 2026,
                  'amount': 400,
                  'discount': 0,
                  'status': 'paid',
                  'paid_date': '2026-12-22',
                  'before_admission': false,
                },
                {
                  'id': 11,
                  'student': 'Mim Akter',
                  'class': 'Class Four',
                  'month': 'January',
                  'payment_year': 2026,
                  'amount': 400,
                  'discount': 0,
                  'status': 'paid',
                  'paid_date': '2026-01-30',
                },
              ],
            },
          },
        });
      }
      if (path.contains('students-by-class')) {
        return const _StubResponse(200, {
          'success': true,
          'data': [
            {'id': 34, 'name': 'Mou Rani'},
          ],
        });
      }
      if (path.contains('/create')) {
        return const _StubResponse(200, {
          'success': true,
          'data': {
            'classes': [
              {'id': 3, 'name': 'Class Four'},
            ],
            'students': [],
          },
        });
      }
      return const _StubResponse(200, {
        'success': true,
        'data': {'amount': 400},
      });
    });

    await tester.pumpWidget(
      _app(
        AdminFeeCollectScreen(
          session: _session(),
          initialClassId: '3',
          initialStudentId: '34',
          initialMonth: 'December',
          initialYear: 2026,
          service: AdminFeesService(dio: _dio(adapter), retryDelays: const []),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(const Key('fee-month-December')),
        matching: find.text('Paid'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('fee-month-December')),
        matching: find.text('Due'),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('fee-month-January')),
        matching: find.text('Paid'),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('fee-month-December')),
        matching: find.byIcon(Icons.check_circle_rounded),
      ),
      findsOneWidget,
    );

    final dueLabel = tester.widget<Text>(
      find.descendant(
        of: find.byKey(const Key('fee-month-November')),
        matching: find.text('Due'),
      ),
    );
    expect(dueLabel.style?.color, AppColors.error);
  });

  testWidgets('fee collection only marks months from the admission month due', (
    tester,
  ) async {
    _viewport(tester);
    final adapter = _RouteAdapter((options) {
      final path = options.path;
      if (path.contains('student-report')) {
        return const _StubResponse(200, {
          'success': true,
          'message': null,
          'redirect_to': '/api/v1/admin/monthly-fees',
        });
      }
      if (path.endsWith('/monthly-fees/create')) {
        return const _StubResponse(200, {
          'success': true,
          'data': {
            'classes': [
              {'id': 9, 'name': 'Class Five'},
            ],
          },
        });
      }
      if (path.contains('students-by-class')) {
        return const _StubResponse(200, {
          'success': true,
          'students': [
            {
              'id': 39,
              'student_id': '47442007',
              'name': 'Mobile student 2',
              'class_name': 'Class Five',
            },
          ],
        });
      }
      if (path.endsWith('/students/39')) {
        return const _StubResponse(200, {
          'success': true,
          'data': {
            'student': {
              'id': 39,
              'student_id': '47442007',
              'name': 'Mobile student 2',
              'admission_date': null,
              'joined_on': '2026-12-21',
            },
          },
        });
      }
      if (path.endsWith('/monthly-fee-amounts')) {
        return const _StubResponse(200, {
          'success': true,
          'data': {
            'feeAmounts': {
              'current_page': 1,
              'last_page': 1,
              'data': [
                {
                  'id': 2,
                  'class': 'Class Five',
                  'amount': 500,
                  'status': 'active',
                },
              ],
            },
          },
        });
      }
      if (path.endsWith('/monthly-fees')) {
        return const _StubResponse(200, {
          'success': true,
          'data': {
            'monthlyFees': {'current_page': 1, 'last_page': 1, 'data': []},
          },
        });
      }
      return const _StubResponse(200, {
        'success': true,
        'data': {'amount': 500},
      });
    });

    await tester.pumpWidget(
      _app(
        AdminFeeCollectScreen(
          session: _session(),
          initialClassId: '9',
          initialStudentId: '39',
          initialYear: 2026,
          service: AdminFeesService(dio: _dio(adapter), retryDelays: const []),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(const Key('fee-month-December')),
        matching: find.text('Due'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('fee-month-January')),
        matching: find.text('Due'),
      ),
      findsNothing,
    );
    expect(find.byKey(const Key('fee-month-December')), findsOneWidget);
    expect(find.byKey(const Key('fee-month-January')), findsNothing);
    expect(find.byKey(const Key('fee-month-November')), findsNothing);
  });

  testWidgets('record monthly fee shows a loader until month statuses load', (
    tester,
  ) async {
    _viewport(tester);
    final adapter = _DelayedRouteAdapter((options) {
      final path = options.path;
      if (path.contains('student-report')) {
        return const _StubResponse(200, {
          'success': true,
          'data': {
            'months': [
              {'month': 'December', 'status': 'unpaid', 'amount': 500},
              {'month': 'November', 'status': 'paid', 'amount': 500},
            ],
          },
        });
      }
      if (path.endsWith('/students/39')) {
        return const _StubResponse(200, {
          'success': true,
          'data': {
            'student': {
              'id': 39,
              'name': 'Mobile student 2',
              'admission_date': null,
              'joined_on': '2026-12-21',
            },
          },
        });
      }
      if (path.endsWith('/monthly-fees/create')) {
        return const _StubResponse(200, {
          'success': true,
          'data': {
            'classes': [
              {'id': 9, 'name': 'Class Five'},
            ],
            'students': [
              {'id': 39, 'name': 'Mobile student 2'},
            ],
          },
        });
      }
      if (path.contains('students-by-class')) {
        return const _StubResponse(200, {
          'success': true,
          'students': [
            {'id': 39, 'name': 'Mobile student 2'},
          ],
        });
      }
      if (path.endsWith('/monthly-fees')) {
        return const _StubResponse(200, {
          'success': true,
          'data': {
            'monthlyFees': {'current_page': 1, 'last_page': 1, 'data': []},
          },
        });
      }
      return const _StubResponse(200, {
        'success': true,
        'data': {'amount': 500},
      });
    });

    await tester.pumpWidget(
      _app(
        AdminFeeCollectScreen(
          session: _session(),
          initialClassId: '9',
          initialStudentId: '39',
          initialYear: 2026,
          service: AdminFeesService(dio: _dio(adapter), retryDelays: const []),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      find.byKey(const ValueKey('admin_fee_months_loading')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('fee-month-December')), findsNothing);

    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('admin_fee_months_loading')),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('fee-month-December')),
        matching: find.text('Due'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('fee-month-January')),
        matching: find.text('Due'),
      ),
      findsNothing,
    );
    expect(find.byKey(const Key('fee-month-January')), findsNothing);
  });

  testWidgets('month validation error appears under the month grid', (
    tester,
  ) async {
    _viewport(tester);
    final adapter = _RouteAdapter((options) {
      final path = options.path;
      if (path.contains('student-report')) {
        return const _StubResponse(200, {
          'success': true,
          'data': {'monthly_fees': []},
        });
      }
      if (path.contains('students-by-class')) {
        return const _StubResponse(200, {
          'success': true,
          'data': [
            {'id': 1, 'name': 'Rahim'},
          ],
        });
      }
      if (path.contains('/create')) {
        return const _StubResponse(200, {
          'success': true,
          'data': {
            'classes': [
              {'id': 3, 'name': 'Class Three'},
            ],
            'students': [
              {'id': 1, 'name': 'Rahim'},
            ],
          },
        });
      }
      if (options.method == 'POST' && path.endsWith('/admin/monthly-fees')) {
        return const _StubResponse(422, {
          'message': 'The month has already been taken.',
          'errors': {
            'month': ['The month has already been taken.'],
          },
        });
      }
      return const _StubResponse(200, {
        'success': true,
        'data': {'amount': 1200},
      });
    });

    await tester.pumpWidget(
      _app(
        AdminFeeCollectScreen(
          session: _session(),
          initialClassId: '3',
          initialStudentId: '1',
          initialMonth: 'April',
          initialYear: 2026,
          service: AdminFeesService(dio: _dio(adapter), retryDelays: const []),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.textContaining('April could not be saved.'), findsOneWidget);
    expect(
      find.textContaining('The month has already been taken.'),
      findsOneWidget,
    );
    final message = tester.getTopLeft(
      find.byKey(const Key('fee-partial-message')),
    );
    final december = tester.getBottomLeft(
      find.byKey(const Key('fee-month-December')),
    );
    final payment = tester.getTopLeft(find.text('Payment'));
    expect(message.dy, greaterThan(december.dy));
    expect(message.dy, lessThan(payment.dy));
  });

  testWidgets('collection from dues updates the pending monthly fee', (
    tester,
  ) async {
    _viewport(tester);
    final methods = <String>[];
    final adapter = _RouteAdapter((options) {
      final path = options.path;
      if (options.method == 'PUT' || options.method == 'POST') {
        if (path.contains('/monthly-fees')) {
          methods.add('${options.method} $path');
          return const _StubResponse(200, {
            'success': true,
            'data': {'id': 15, 'monthly_fee_id': 15},
          });
        }
      }
      if (path.contains('student-report')) {
        return const _StubResponse(200, {
          'success': true,
          'data': {'monthly_fees': []},
        });
      }
      if (path.contains('students-by-class')) {
        return const _StubResponse(200, {
          'success': true,
          'data': [
            {'id': 1, 'name': 'Rahim'},
          ],
        });
      }
      if (path.contains('/create')) {
        return const _StubResponse(200, {
          'success': true,
          'data': {
            'classes': [
              {'id': 3, 'name': 'Class Three'},
            ],
            'students': [
              {'id': 1, 'name': 'Rahim'},
            ],
          },
        });
      }
      if (options.method == 'GET' &&
          RegExp(r'/monthly-fees/\d+$').hasMatch(path)) {
        return _StubResponse(200, {
          'success': true,
          'data': _monthlyFee(id: 15, month: 'January', status: 'paid'),
        });
      }
      return const _StubResponse(200, {
        'success': true,
        'data': {'amount': 1200},
      });
    });
    final due = AdminMonthlyFee.fromJson(_monthlyFee(id: 15, month: 'January'));

    await tester.pumpWidget(
      _app(
        AdminFeeCollectScreen(
          session: _session(),
          initialFee: due,
          feeId: due.id,
          initialClassId: '3',
          initialStudentId: '1',
          initialMonth: 'January',
          initialYear: 2026,
          collectFromDues: true,
          dueRecords: [due],
          service: AdminFeesService(dio: _dio(adapter), retryDelays: const []),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -1600),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(methods, ['PUT /admin/monthly-fees/15']);
    expect(find.text('View receipt'), findsOneWidget);
  });
}
