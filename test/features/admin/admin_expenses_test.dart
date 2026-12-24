import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/app/theme/app_theme.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_fees_service.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_v1_service.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_fees.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_form_models.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_session.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_v1_models.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_expenses_screen.dart';
import 'package:pathshala_bondhu/shared/localization/app_localizations.dart';
import 'package:pathshala_bondhu/shared/widgets/app_surface_dropdown.dart';

class _FakeV1Service implements AdminV1Service {
  final List<Map<String, Object?>> expenseCalls = [];
  Map<String, dynamic>? savedExpense;

  @override
  Future<AdminPage<AdminExpense>> getExpenses({
    int? month,
    int? year,
    String? type,
    String? search,
    int page = 1,
  }) async {
    expenseCalls.add({'month': month, 'year': year, 'page': page});
    final all = [
      const AdminExpense(
        id: '1',
        amount: 100,
        date: '2026-12-05',
        expenseType: 'Electricity',
      ),
      const AdminExpense(
        id: '2',
        amount: 200,
        date: '2026-11-05',
        expenseType: 'Rent',
      ),
      const AdminExpense(
        id: '3',
        amount: 400,
        date: '2025-03-05',
        expenseType: 'Rent',
      ),
    ];
    final filtered = all
        .where((expense) {
          final parsed = DateTime.tryParse(expense.date ?? '');
          if (parsed == null) return false;
          if (year != null && parsed.year != year) return false;
          if (month != null && parsed.month != month) return false;
          return true;
        })
        .toList(growable: false);
    return AdminPage(items: filtered, page: page, hasMore: false);
  }

  @override
  Future<AdminExpenseOptions> getExpenseCreateOptions() async {
    return const AdminExpenseOptions(
      types: [AdminOption(id: '1', label: 'Electricity')],
    );
  }

  @override
  Future<AdminMutationResult> createExpense(Map<String, dynamic> fields) async {
    savedExpense = fields;
    return const AdminMutationResult(message: 'Saved');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeFeesService implements AdminFeesService {
  final List<Map<String, Object?>> collectedCalls = [];

  @override
  Future<AdminCollectedFeePage> getCollectedFees({
    String? classId,
    String? month,
    int? year,
    String? source,
    int page = 1,
  }) async {
    collectedCalls.add({'month': month, 'year': year, 'page': page});
    final all = [
      const AdminCollectedFee(
        id: '1',
        source: 'other',
        studentName: 'Rahim',
        date: '2026-12-05',
        amount: 150,
        month: 'December',
        year: 2026,
      ),
      const AdminCollectedFee(
        id: '2',
        source: 'monthly',
        studentName: 'Karim',
        date: '2026-11-05',
        amount: 250,
        month: 'November',
        year: 2026,
      ),
    ];
    final filtered = all
        .where((item) {
          if (year != null && item.year != year) return false;
          if ((month ?? '').trim().isNotEmpty && item.month != month) {
            return false;
          }
          return true;
        })
        .toList(growable: false);
    final total = filtered.fold<num>(0, (sum, item) => sum + item.amount);
    return AdminCollectedFeePage(
      items: filtered,
      page: page,
      hasMore: false,
      lastPage: 1,
      totalCollected: total,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _session = AdminSession(
  user: AdminUser(id: '1', name: 'School Manager'),
  school: AdminSchool(id: '1', name: 'Demo School', isActive: true),
  features: {'Expenses & finance'},
);

Widget _app(AdminV1Service service, AdminFeesService feesService) {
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
      home: AdminExpensesScreen(
        session: _session,
        service: service,
        feesService: feesService,
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('expense parses a nested expense type name', () {
    final expense = AdminExpense.fromJson({
      'id': 1,
      'amount': 100,
      'date': '2026-12-20',
      'expense_type': {'id': 5, 'name': 'Electricity'},
    });

    expect(expense.expenseType, 'Electricity');
  });

  testWidgets(
    'accounting filters by month/year and totals income and expenses',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final service = _FakeV1Service();
      final feesService = _FakeFeesService();
      await tester.pumpWidget(_app(service, feesService));
      await tester.pumpAndSettle();

      expect(find.text('Total expenses: ৳700'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('admin_expenses_filter_button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('admin_expenses_filter_tab_income')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply filters'));
      await tester.pumpAndSettle();

      expect(feesService.collectedCalls, isNotEmpty);
      expect(find.text('Total income: ৳400'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('admin_expenses_filter_button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(AppSurfaceDropdown<int>).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('2026').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply filters'));
      await tester.pumpAndSettle();
      expect(find.text('Total income: ৳400'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('admin_expenses_filter_button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(AppSurfaceDropdown<int>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('December').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply filters'));
      await tester.pumpAndSettle();
      expect(find.text('Total income: ৳150'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('admin_expenses_filter_button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('admin_expenses_filter_tab_expenses')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply filters'));
      await tester.pumpAndSettle();
      expect(find.text('Total expenses: ৳100'), findsOneWidget);
      expect(service.expenseCalls.last['month'], 12);
      expect(service.expenseCalls.last['year'], 2026);
    },
  );

  testWidgets('expense form sends the expense type name', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final service = _FakeV1Service();
    await tester.pumpWidget(_app(service, _FakeFeesService()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Add expense'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '4500');
    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Electricity').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(service.savedExpense?['expense_type'], 'Electricity');
    expect(service.savedExpense?['amount'], 4500);
  });
}
