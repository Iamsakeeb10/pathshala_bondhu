import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_fees_service.dart';
import 'package:pathshala_bondhu/features/admin/providers/admin_fees_providers.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);

  final Map<String, dynamic> Function(RequestOptions options) handler;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(handler(options)),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

AdminFeesService _service(_Adapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'));
  dio.httpClientAdapter = adapter;
  return AdminFeesService(
    dio: dio,
    retryDelays: const [Duration.zero],
    sleep: (_) async {},
  );
}

Map<String, dynamic> _page(List<Map<String, dynamic>> data, {int last = 1}) => {
  'current_page': 1,
  'last_page': last,
  'data': data,
};

void main() {
  test('unpaid dues parse students returned by the live endpoint', () async {
    final adapter = _Adapter(
      (_) => {
        'success': true,
        'data': {
          'students': _page([
            {
              'id': 39,
              'student_id': 47442007,
              'name': 'Mobile student 2',
              'class': 'Class Five',
              'roll_no': 22,
              'fee_amount': 500,
              'status': 'unbilled',
              'monthly_fee_id': null,
            },
          ]),
        },
      },
    );
    final page = await _service(adapter).getUnpaidFees();

    expect(page.items, hasLength(1));
    expect(page.items.single.studentName, 'Mobile student 2');
    expect(page.items.single.studentId, '39');
    expect(page.items.single.className, 'Class Five');
    expect(page.items.single.amount, 500);
  });

  test('unpaid dues load every page of the students list', () async {
    Map<String, dynamic> row(int id, String name, String klass, int amount) => {
      'id': id,
      'student_id': 1000 + id,
      'name': name,
      'class': klass,
      'fee_amount': amount,
      'status': 'unbilled',
      'monthly_fee_id': null,
    };
    final adapter = _Adapter((options) {
      final page = int.tryParse('${options.queryParameters['page'] ?? 1}') ?? 1;
      return {
        'success': true,
        'data': {
          'students': {
            'current_page': page,
            'last_page': 2,
            'next_page_url': page == 1
                ? 'https://example.test/api/v1/admin/monthly-fees/unpaid?page=2'
                : null,
            'total': 3,
            'data': page == 1
                ? [
                    row(39, 'Mobile student 2', 'Class Five', 500),
                    row(14, 'Nayeem Ahmed', 'Class Five', 500),
                  ]
                : [row(40, 'Mobi student with fee', 'Class Four', 400)],
          },
        },
      };
    });

    final page = await _service(adapter).getUnpaidFees();

    expect(adapter.requests.map((request) => request.queryParameters['page']), [
      1,
      2,
    ]);
    expect(page.items.map((item) => item.studentName), [
      'Mobile student 2',
      'Nayeem Ahmed',
      'Mobi student with fee',
    ]);
    expect(page.items.fold<num>(0, (sum, item) => sum + item.payable), 1400);
  });

  test('dues filter by class name, month, and year', () async {
    final adapter = _Adapter((options) {
      if (options.path.contains('unpaid')) {
        return {
          'success': true,
          'data': {
            'students': _page([
              {
                'id': 39,
                'student_id': 47442007,
                'name': 'Mobile student 2',
                'class': 'Class Five',
                'fee_amount': 500,
                'status': 'unbilled',
                'monthly_fee_id': null,
              },
              {
                'id': 40,
                'student_id': 94695506,
                'name': 'Mobi student with fee',
                'class': 'Class Four',
                'fee_amount': 400,
                'status': 'unbilled',
                'monthly_fee_id': null,
              },
            ]),
          },
        };
      }
      return {
        'success': true,
        'data': {
          'classes': [
            {'id': 9, 'name': 'Class Five'},
            {'id': 10, 'name': 'Class Four'},
          ],
        },
      };
    });
    final provider = AdminUnpaidFeesProvider(service: _service(adapter));
    await provider.initialize();
    await provider.loadClasses();

    expect(provider.items, hasLength(2));
    provider.updateFilters(classId: '9');
    expect(provider.items.single.studentName, 'Mobile student 2');

    final now = DateTime.now();
    provider.updateFilters(
      month: 'January',
      year: now.year == 2000 ? 2001 : 2000,
    );
    expect(provider.items, isEmpty);

    const months = [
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
    ];
    provider.updateFilters(month: months[now.month - 1], year: now.year);
    expect(provider.items, hasLength(2));
  });

  test('class fees parse feeAmounts and filter by class and status', () async {
    final adapter = _Adapter(
      (_) => {
        'success': true,
        'data': {
          'feeAmounts': _page([
            {'id': 3, 'class': 'Class Four', 'amount': 400, 'status': 'active'},
            {
              'id': 2,
              'class': 'Class Five',
              'amount': 500,
              'status': 'inactive',
            },
          ]),
          'classes': [
            {'id': 9, 'name': 'Class Five'},
            {'id': 10, 'name': 'Class Four'},
          ],
        },
      },
    );
    final provider = AdminClassFeesProvider(service: _service(adapter));
    await provider.initialize();
    await provider.loadClasses();

    expect(provider.amounts, hasLength(2));
    expect(provider.amounts.first.className, 'Class Four');

    provider.updateFilters(classId: '10');
    expect(provider.amounts.single.className, 'Class Four');

    provider.updateFilters(status: 'inactive');
    expect(provider.amounts.single.className, 'Class Five');
  });

  test(
    'class report is built from monthly fees when the endpoint redirects',
    () async {
      final adapter = _Adapter((options) {
        final path = options.path;
        if (path.contains('class-report')) {
          return {
            'success': true,
            'message': null,
            'redirect_to': '/api/v1/admin/monthly-fees',
          };
        }
        if (path.contains('students-by-class')) {
          return {
            'success': true,
            'students': [
              {'id': 13, 'name': 'Rakib Hasan', 'class_name': 'Class Five'},
              {'id': 14, 'name': 'Nayeem Ahmed', 'class_name': 'Class Five'},
            ],
          };
        }
        if (path.endsWith('/monthly-fee-amounts')) {
          return {
            'success': true,
            'data': {
              'feeAmounts': _page([
                {
                  'id': 2,
                  'class': 'Class Five',
                  'amount': 500,
                  'status': 'active',
                },
              ]),
            },
          };
        }
        if (path.endsWith('/monthly-fees/create')) {
          return {
            'success': true,
            'data': {
              'classes': [
                {'id': 9, 'name': 'Class Five'},
              ],
            },
          };
        }
        if (path.endsWith('/monthly-fees')) {
          return {
            'success': true,
            'data': {
              'monthlyFees': _page([
                {
                  'id': 17,
                  'student': 'Rakib Hasan',
                  'class': 'Class Five',
                  'month': 'January',
                  'payment_year': 2025,
                  'amount': 500,
                  'discount': 0,
                  'status': 'paid',
                },
              ]),
            },
          };
        }
        return {'success': true, 'data': {}};
      });

      final report = await _service(
        adapter,
      ).getClassFeeReport(classId: '9', year: 2025);

      expect(report.className, 'Class Five');
      expect(report.rows, hasLength(2));
      expect(report.paidAmount, 500);
      expect(report.dueAmount, greaterThan(0));
      expect(
        report.rows.firstWhere((row) => row.label == 'Rakib Hasan').paidAmount,
        500,
      );
      expect(
        report.rows.firstWhere((row) => row.label == 'Nayeem Ahmed').status,
        'unpaid',
      );
    },
  );

  test('other fees filter by class and month', () async {
    final adapter = _Adapter((options) {
      if (options.path.contains('/finances')) {
        return {
          'success': true,
          'data': {
            'finances': _page([
              {
                'id': 1,
                'student_name': 'Rahim',
                'class_name': 'Class Five',
                'date': '2026-12-05',
                'amount': 150,
              },
              {
                'id': 2,
                'student_name': 'Karim',
                'class_name': 'Class Four',
                'date': '2026-11-05',
                'amount': 250,
              },
            ]),
          },
        };
      }
      return {
        'success': true,
        'data': {
          'classes': [
            {'id': 9, 'name': 'Class Five'},
            {'id': 10, 'name': 'Class Four'},
          ],
        },
      };
    });
    final provider = AdminOtherFeesProvider(service: _service(adapter));
    await provider.initialize();
    await provider.loadFilterOptions();

    expect(provider.filteredReceipts, hasLength(2));
    provider.updateFilters(classId: '9');
    expect(provider.filteredReceipts.single.studentName, 'Rahim');
    provider.updateFilters(month: 'November', year: 2026);
    expect(provider.filteredReceipts.single.studentName, 'Karim');
  });
}
