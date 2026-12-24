import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/app/theme/app_theme.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_fees_service.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_fees.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_form_models.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_session.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_fee_collect_screen.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_fee_reports_screen.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_fees_screen.dart';
import 'package:pathshala_bondhu/features/admin/utils/admin_navigation.dart';
import 'package:pathshala_bondhu/app/theme/opaque_slide_page_transitions_builder.dart';
import 'package:pathshala_bondhu/shared/widgets/loading_shimmer.dart';
import 'dart:async';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_monthly_fee_receipt_screen.dart';
import 'package:pathshala_bondhu/features/admin/presentation/widgets/admin_fee_widgets.dart';
import 'package:pathshala_bondhu/features/admin/providers/admin_fees_providers.dart';
import 'package:pathshala_bondhu/shared/localization/app_localizations.dart';

class _StubResponse {
  const _StubResponse(this.statusCode, this.data);

  final int statusCode;
  final dynamic data;
}

class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter(List<_StubResponse> responses)
    : _responses = List.of(responses);

  final List<_StubResponse> _responses;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final response = _responses.length > 1
        ? _responses.removeAt(0)
        : _responses.first;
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

AdminFeesService _service(HttpClientAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  dio.httpClientAdapter = adapter;
  return AdminFeesService(
    dio: dio,
    retryDelays: const [Duration.zero],
    sleep: (_) async {},
  );
}

class _DelayedReportAdapter implements HttpClientAdapter {
  final Completer<void> _gate = Completer<void>();

  void complete() {
    if (!_gate.isCompleted) _gate.complete();
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path.contains('student-report')) {
      await _gate.future;
      return ResponseBody.fromString(
        jsonEncode({
          'success': true,
          'data': {
            'student_name': 'Rahim',
            'year': 2026,
            'total_amount': 1200,
            'paid_amount': 1200,
            'due_amount': 0,
            'monthly_fees': [
              {'month': 'December', 'amount': 1200, 'status': 'paid'},
            ],
          },
        }),
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString(
      jsonEncode({
        'success': true,
        'data': {'classes': <dynamic>[]},
      }),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _StubFeesService implements AdminFeesService {
  final AdminMonthlyFee fee = const AdminMonthlyFee(
    id: '10',
    studentId: '1',
    studentName: 'Rahim',
    classId: '3',
    className: 'Class Three',
    rollNo: '7',
    parentPhone: '01700000000',
    month: 'December',
    paymentYear: 2026,
    amount: 1200,
    discount: 100,
    status: 'pending',
    notes: 'Cash',
  );

  final AdminMonthlyFeeOptions monthlyOptions = const AdminMonthlyFeeOptions(
    classes: [AdminOption(id: '3', label: 'Class Three')],
    students: [AdminOption(id: '1', label: 'Rahim')],
  );

  String? lastSavedMonth;
  Map<String, dynamic>? lastMissing;

  @override
  Future<AdminMonthlyFeePage> getMonthlyFees({
    String? classId,
    String? month,
    int? year,
    String? status,
    String? search,
    int page = 1,
  }) async {
    return AdminMonthlyFeePage(
      items: [fee],
      page: page,
      total: 1,
      totalAmount: 1100,
      monthSummary: const AdminMonthlyFeeMonthSummary(
        currentMonth: 'December 2026',
        totalCount: 4,
        paidCount: 4,
        pendingCount: 0,
        unbilledCount: 26,
        paidAmount: 1700,
        pendingAmount: 0,
        unbilledAmount: 11200,
        discountTotal: 100,
      ),
    );
  }

  @override
  Future<AdminMonthlyFee> getMonthlyFee(String id) async => fee;

  @override
  Future<AdminMonthlyFeeOptions> getMonthlyFeeCreateOptions() async =>
      monthlyOptions;

  @override
  Future<AdminMonthlyFeeOptions> getMonthlyFeeEditOptions(String id) async =>
      monthlyOptions;

  @override
  Future<AdminMutationResult> createMonthlyFee({
    required Map<String, dynamic> fields,
  }) async {
    lastSavedMonth = fields['month']?.toString();
    lastMissing = fields;
    return const AdminMutationResult(message: 'Saved');
  }

  @override
  Future<AdminMutationResult> updateMonthlyFee(
    String id, {
    required Map<String, dynamic> fields,
  }) async {
    lastSavedMonth = fields['month']?.toString();
    return const AdminMutationResult(message: 'Updated');
  }

  @override
  Future<num?> getClassMonthlyFeeAmount(String classId) async => 1200;

  @override
  Future<List<AdminOption>> getStudentsByClass(String classId) async => const [
    AdminOption(id: '1', label: 'Rahim', subtitle: '01700000000'),
  ];

  @override
  Future<List<AdminFeeType>> getFeeTypes() async => const [
    AdminFeeType(id: '1', name: 'Exam Fee', description: 'Per exam'),
  ];

  @override
  Future<List<AdminMonthlyFeeAmount>> getMonthlyFeeAmounts() async => const [
    AdminMonthlyFeeAmount(
      id: '1',
      classId: '3',
      className: 'Class Three',
      amount: 1200,
    ),
  ];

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
    features: {'Fee collection', 'Expenses & finance', 'SMS & notifications'},
  );
}

AdminSession _viewOnlyFeesSession() {
  return const AdminSession(
    user: AdminUser(id: '2', name: 'Accountant'),
    school: AdminSchool(id: '1', name: 'Demo School', isActive: true),
    features: {'Fee collection'},
    access: AdminAccess(
      role: 'Accountant',
      permissions: {
        'fee_collection': {'view'},
      },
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

Map<String, dynamic> _feeJson({int id = 10, String status = 'paid'}) {
  return {
    'id': id,
    'student_id': 1,
    'student': {'id': 1, 'name': 'Rahim', 'class_name': 'Class Three'},
    'class_id': 3,
    'month': 'December',
    'payment_year': 2026,
    'amount': 1200,
    'discount': 200,
    'status': status,
    'paid_date': '2026-12-20',
    'notes': 'Cash',
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('service sends monthly fee filters and parses page', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(200, {
        'success': true,
        'data': {
          'monthly_fees': [_feeJson()],
          'current_page': 2,
          'last_page': 3,
          'total': 12,
        },
      }),
    ]);
    final service = _service(adapter);

    final page = await service.getMonthlyFees(
      classId: ' 3 ',
      month: 'December',
      year: 2026,
      status: 'paid',
      search: ' Rahim ',
      page: 2,
    );

    expect(adapter.requests.single.path, '/admin/monthly-fees');
    expect(adapter.requests.single.queryParameters, {
      'page': 2,
      'class_id': '3',
      'month': 'December',
      'year': 2026,
      'status': 'paid',
      'search': 'Rahim',
    });
    expect(page.items.single.studentName, 'Rahim');
    expect(page.items.single.payable, 1000);
    expect(page.hasMore, isTrue);
    expect(page.total, 12);
  });

  test('monthly fee page parses the current-month summary', () {
    final page = AdminMonthlyFeePage.fromPayload({
      'monthlyFees': {
        'current_page': 1,
        'last_page': 1,
        'total': 14,
        'data': [_feeJson()],
      },
      'totalPaid': 6300,
      'totalAmount': 6300,
      'currentMonth': 'December 2026',
      'currentMonthTotals': {
        'total_count': 4,
        'paid_count': 4,
        'pending_count': 0,
        'paid_amount': 1700,
        'pending_amount': 0,
        'discount_total': 100,
        'unbilled_count': 26,
        'unbilled_amount': 11200,
      },
    });

    final summary = page.monthSummary;
    expect(summary, isNotNull);
    expect(summary!.currentMonth, 'December 2026');
    expect(summary.collected, 1700);
    expect(summary.stillDue, 11200);
    expect(summary.totalToCollect, 12900);
    expect(summary.discountTotal, 100);
    expect(summary.recordsCreated, 4);
    expect(page.totalPaid, 6300);
  });

  test('service parses monthly fee detail wrapped in monthlyFee', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(200, {
        'success': true,
        'data': {
          'monthlyFee': {
            'id': 18,
            'class_id': 10,
            'student_id': 34,
            'student': 'Mou Rani',
            'class': 'Class Four',
            'month': 'December',
            'payment_year': 2026,
            'amount': 400,
            'discount': 0,
            'status': 'paid',
            'paid_date': '2026-12-22',
            'notes': 'Cash',
          },
        },
      }),
    ]);
    final service = _service(adapter);

    final fee = await service.getMonthlyFee('18');

    expect(adapter.requests.single.path, '/admin/monthly-fees/18');
    expect(fee.id, '18');
    expect(fee.studentId, '34');
    expect(fee.classId, '10');
    expect(fee.studentName, 'Mou Rani');
    expect(fee.className, 'Class Four');
    expect(fee.month, 'December');
    expect(fee.paymentYear, 2026);
    expect(fee.amount, 400);
    expect(fee.status, 'paid');
    expect(fee.payable, 400);
  });

  test('monthly fee names are not treated as ids', () {
    final fee = AdminMonthlyFee.fromJson({
      'id': 18,
      'student': 'Mou Rani',
      'class': 'Class Four',
      'month': 'December',
      'payment_year': 2026,
      'amount': 400,
      'status': 'paid',
    });

    expect(fee.studentId, isNull);
    expect(fee.classId, isNull);
    expect(fee.studentName, 'Mou Rani');
    expect(fee.className, 'Class Four');
  });

  test('service posts monthly fee and fee collection payloads', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(200, {
        'success': true,
        'data': {'id': 1},
      }),
      _StubResponse(200, {
        'success': true,
        'data': {'message': 'Saved'},
      }),
    ]);
    final service = _service(adapter);

    await service.createMonthlyFee(
      fields: {
        'student_id': '1',
        'payment_year': 2026,
        'month': 'December',
        'amount': 1200,
        'discount': 0,
        'status': 'paid',
        'paid_date': '2026-12-20',
      },
    );
    await service.createFeeCollection(
      classId: '3',
      studentId: '1',
      date: '2026-12-20',
      fees: const [
        AdminFeeLine(feeTypeId: '2', amount: 500),
        AdminFeeLine(feeTypeId: '3', amount: 150),
      ],
    );

    expect(adapter.requests.first.path, '/admin/monthly-fees');
    expect(adapter.requests.first.method, 'POST');
    expect(adapter.requests.first.data['month'], 'December');
    expect(adapter.requests.last.path, '/admin/fee-collections');
    expect(adapter.requests.last.data['class_id'], 3);
    expect(adapter.requests.last.data['fees'], [
      {'fee_type_id': 2, 'amount': 500},
      {'fee_type_id': 3, 'amount': 150},
    ]);
  });

  test('service sends reminder and parses class report', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(200, {
        'success': true,
        'data': {'message': 'Sent'},
      }),
      _StubResponse(200, {
        'success': true,
        'data': {
          'class_name': 'Class Three',
          'year': 2026,
          'total_amount': 3600,
          'paid_amount': 2400,
          'due_amount': 1200,
          'monthly_fees': [
            {'month': 'December', 'amount': 1200, 'status': 'paid'},
          ],
        },
      }),
    ]);
    final service = _service(adapter);

    final result = await service.sendFeeReminder(
      title: 'Fee reminder',
      message: 'Please pay',
      audience: 'class',
      deliveryChannel: 'both',
      classId: '3',
    );
    final report = await service.getClassFeeReport(classId: '3', year: 2026);

    expect(result.message, 'Sent');
    expect(adapter.requests.first.path, '/admin/notifications/send');
    expect(adapter.requests.first.data, {
      'title': 'Fee reminder',
      'message': 'Please pay',
      'type': 'class',
      'delivery_channel': 'both',
      'class_id': 3,
    });
    expect(adapter.requests.last.path, '/admin/monthly-fees/class-report');
    expect(adapter.requests.last.queryParameters, {
      'class_id': '3',
      'year': 2026,
    });
    expect(report.className, 'Class Three');
    expect(report.totalAmount, 3600);
    expect(report.dueAmount, 1200);
    expect(report.rows.single.label, 'December');
  });

  test('unpaid provider filters locally by search and class', () async {
    final now = DateTime.now();
    final currentMonth = const [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ][now.month - 1];
    final adapter = _RecordingAdapter([
      _StubResponse(200, {
        'success': true,
        'data': {
          'years': [now.year],
          'unpaid_fees': [
            _feeJson(id: 1, status: 'pending'),
            {
              ..._feeJson(id: 2, status: 'pending'),
              'class_id': 4,
              'class_name': 'Class Four',
              'student': {'id': 2, 'name': 'Karim'},
            },
          ],
        },
      }),
    ]);
    final provider = AdminUnpaidFeesProvider(service: _service(adapter));
    await provider.initialize();
    await provider.updateFilters(month: currentMonth, year: now.year);

    expect(provider.items, hasLength(2));
    expect(provider.totalDue, 2000);
    await provider.setClassFilter('4');
    expect(provider.items.single.studentName, 'Karim');
    provider.setSearch('none');
    expect(provider.items, isEmpty);
  });

  testWidgets('fees screen shows monthly fees and dues summary', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final service = _StubFeesService();
    await tester.pumpWidget(
      _app(AdminFeesScreen(session: _adminSession(), service: service)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Monthly fees'), findsWidgets);
    expect(find.text('Rahim'), findsWidgets);
    expect(find.text('December 2026'), findsWidgets);
    expect(find.text('Total to collect'), findsOneWidget);
    expect(find.text('৳12,900'), findsOneWidget);
    expect(find.text('Collected'), findsOneWidget);
    expect(find.text('৳1,700'), findsOneWidget);
    expect(find.text('Still due'), findsOneWidget);
    expect(find.text('৳11,200'), findsOneWidget);
    expect(find.text('Discount given'), findsOneWidget);
    expect(find.text('৳100'), findsOneWidget);
    expect(find.text('Fee records created'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('admin_fees_collect_button')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('admin_fees_reminder_button')),
      findsNothing,
    );

    await tester.tap(find.byKey(const ValueKey('admin_fees_more_button')));
    await tester.pumpAndSettle();
    expect(find.text('Share fee list'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('admin_fees_reminder_button')),
      findsOneWidget,
    );
    await tester.tapAt(const Offset(10, 800));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('admin_fees_filter_button')));
    await tester.pumpAndSettle();
    expect(find.text('Dues'), findsOneWidget);
    expect(find.text('Other fees'), findsOneWidget);
    expect(find.text('Income & Expenses'), findsOneWidget);
    expect(find.text('Fee types'), findsOneWidget);
    expect(find.text('Class fees'), findsOneWidget);
  });

  testWidgets('fees screen hides actions for view-only staff', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _app(
        AdminFeesScreen(
          session: _viewOnlyFeesSession(),
          service: _StubFeesService(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Monthly fees'), findsWidgets);
    expect(
      find.byKey(const ValueKey('admin_fees_collect_button')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('admin_fees_reminder_button')),
      findsNothing,
    );
    await tester.tap(find.byKey(const ValueKey('admin_fees_filter_button')));
    await tester.pumpAndSettle();
    expect(find.text('Other fees'), findsNothing);
    expect(find.text('Income & Expenses'), findsNothing);
  });

  testWidgets('fees screen opens the requested section on the first frame', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _app(
        AdminFeesScreen(
          session: _adminSession(),
          service: _StubFeesService(),
          navigationRequest: const AdminNavigationRequest(
            tab: 'fees',
            section: 'dues',
            sequence: 1,
          ),
        ),
      ),
    );

    await tester.pump();
    expect(find.text('Dues'), findsWidgets);
    expect(find.text('Monthly fees'), findsNothing);
  });

  testWidgets('fee history shows loading before the student report arrives', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final adapter = _DelayedReportAdapter();
    await tester.pumpWidget(
      _app(
        AdminFeeReportsScreen(
          session: _adminSession(),
          service: _service(adapter),
          initialStudentId: '1',
          initialStudentName: 'Rahim',
          studentOnly: true,
        ),
      ),
    );

    await tester.pump();
    expect(find.text('No report loaded'), findsNothing);
    expect(find.byType(LoadingShimmer), findsWidgets);

    adapter.complete();
    await tester.pumpAndSettle();
    expect(find.text('No report loaded'), findsNothing);
    expect(find.text('Rahim'), findsWidgets);
  });

  testWidgets(
    'pushing a page uses the opaque slide without transition errors',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(
            const Locale('en'),
          ).copyWith(platform: TargetPlatform.android),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => const Scaffold(body: Text('Destination')),
                  ),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
      expect(find.text('Destination'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Destination'), findsOneWidget);

      Navigator.of(tester.element(find.text('Destination'))).pop();
      await tester.pumpAndSettle();
      expect(find.text('Open'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  test('Android theme uses the opaque slide page transition', () {
    final theme = AppTheme.lightTheme(const Locale('en'));
    expect(
      theme.pageTransitionsTheme.builders[TargetPlatform.android],
      isA<OpaqueSlidePageTransitionsBuilder>(),
    );
  });

  testWidgets('monthly fee receipt shows details', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final service = _StubFeesService();
    await tester.pumpWidget(
      _app(
        AdminMonthlyFeeReceiptScreen(
          session: _adminSession(),
          feeId: '10',
          initialFee: service.fee,
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Monthly fee receipt'), findsOneWidget);
    expect(find.text('Rahim'), findsOneWidget);
    expect(find.text('৳1,200'), findsOneWidget);
    expect(find.text('৳1,100'), findsOneWidget);
    expect(find.text('Pending'), findsWidgets);
    expect(find.text('Copy receipt'), findsOneWidget);
  });

  testWidgets('collect screen prefills class amount and saves', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final service = _StubFeesService();
    await tester.pumpWidget(
      _app(
        AdminFeeCollectScreen(
          session: _adminSession(),
          initialClassId: '3',
          initialStudentId: '1',
          initialMonth: 'December',
          initialYear: 2026,
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Record monthly fee'), findsOneWidget);
    expect(find.text('December'), findsWidgets);
    final amountField = find.widgetWithText(TextFormField, '1200');
    expect(amountField, findsOneWidget);

    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -1200),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(service.lastSavedMonth, 'December');
  });

  test('unbilled monthly fee is treated as pending', () {
    const fee = AdminMonthlyFee(id: 'student-1', status: 'unbilled');

    expect(fee.isPending, isTrue);
  });

  testWidgets('unbilled dues status shows as unpaid', (tester) async {
    await tester.pumpWidget(
      _app(const Scaffold(body: AdminFeeStatusBadge(status: 'unbilled'))),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unpaid'), findsOneWidget);
    expect(find.text('Pending'), findsNothing);
  });
}
