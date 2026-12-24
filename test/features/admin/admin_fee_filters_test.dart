import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_fees_service.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_fees.dart';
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
      final path = options.path;
      if (path.contains('unpaid')) {
        final classId = '${options.queryParameters['class_id'] ?? ''}';
        final month = '${options.queryParameters['month'] ?? ''}';
        final year = '${options.queryParameters['year'] ?? ''}';
        final now = DateTime.now();
        const monthNames = [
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
        final currentMonth = monthNames[now.month - 1];
        final isCurrentPeriod =
            month.isEmpty || (month == currentMonth && year == '${now.year}');
        final rows = <Map<String, dynamic>>[
          if (isCurrentPeriod && (classId.isEmpty || classId == '9'))
            {
              'id': 39,
              'student_id': 47442007,
              'name': 'Mobile student 2',
              'class': 'Class Five',
              'fee_amount': 500,
              'status': 'unbilled',
              'monthly_fee_id': null,
            },
          if (isCurrentPeriod && (classId.isEmpty || classId == '10'))
            {
              'id': 40,
              'student_id': 94695506,
              'name': 'Mobi student with fee',
              'class': 'Class Four',
              'fee_amount': 400,
              'status': 'unbilled',
              'monthly_fee_id': null,
            },
          if (isCurrentPeriod && (classId.isEmpty || classId == '9'))
            {
              'id': 41,
              'student_id': 12345678,
              'name': 'Billed due',
              'class': 'Class Five',
              'fee_amount': 500,
              'month': currentMonth,
              'payment_year': now.year,
              'status': 'pending',
              'monthly_fee_id': 41,
            },
        ];
        if (classId == '9' && month == 'May' && year == '2026') {
          return {
            'success': true,
            'data': {
              'totalDue': 1000,
              'students': _page([
                {
                  'id': 41,
                  'student_id': 12345678,
                  'name': 'Billed due',
                  'class': 'Class Five',
                  'fee_amount': 500,
                  'status': 'pending',
                  'monthly_fee_id': 41,
                },
                {
                  'id': 43,
                  'student_id': 11223344,
                  'name': 'No fee student',
                  'class': 'Class Five',
                  'fee_amount': 500,
                  'status': 'unbilled',
                  'monthly_fee_id': null,
                },
              ]),
            },
          };
        }
        if (classId == '9' && month == 'June' && year == '2026') {
          return {
            'success': true,
            'data': {
              'totalDue': 1000,
              'students': _page([
                {
                  'id': 39,
                  'student_id': 47442007,
                  'name': 'Mobile student 2',
                  'class': 'Class Five',
                  'fee_amount': 500,
                  'status': 'pending',
                  'monthly_fee_id': 43,
                },
                {
                  'id': 43,
                  'student_id': 11223344,
                  'name': 'No fee student',
                  'class': 'Class Five',
                  'fee_amount': 500,
                  'status': 'unbilled',
                  'monthly_fee_id': null,
                },
              ]),
            },
          };
        }
        if (classId == '9' && month == 'May' && year == '2025') {
          return {
            'success': true,
            'data': {
              'totalDue': 2000,
              'students': _page([
                for (final name in const [
                  'Mobile student 2',
                  'Billed due',
                  'Paid student',
                  'No fee student',
                ])
                  {
                    'id': name.hashCode,
                    'student_id': name.hashCode,
                    'name': name,
                    'class': 'Class Five',
                    'fee_amount': 500,
                    'status': 'unbilled',
                    'monthly_fee_id': null,
                  },
              ]),
            },
          };
        }
        return {
          'success': true,
          'data': {'students': _page(rows)},
        };
      }
      if (path.contains('students-by-class')) {
        final classId = '${options.queryParameters['class_id'] ?? ''}';
        final rows = classId == '10'
            ? [
                {
                  'id': 40,
                  'student_id': 94695506,
                  'name': 'Mobi student with fee',
                  'roll_number': 1,
                  'class_name': 'Class Four',
                },
              ]
            : [
                {
                  'id': 39,
                  'student_id': 47442007,
                  'name': 'Mobile student 2',
                  'roll_number': 22,
                  'class_name': 'Class Five',
                },
                {
                  'id': 41,
                  'student_id': 12345678,
                  'name': 'Billed due',
                  'roll_number': 23,
                  'class_name': 'Class Five',
                },
                {
                  'id': 42,
                  'student_id': 87654321,
                  'name': 'Paid student',
                  'roll_number': 24,
                  'class_name': 'Class Five',
                },
                {
                  'id': 43,
                  'student_id': 11223344,
                  'name': 'No fee student',
                  'roll_number': 25,
                  'class_name': 'Class Five',
                },
              ];
        return {'success': true, 'students': rows};
      }
      if (path.endsWith('/monthly-fee-amounts')) {
        return {
          'success': true,
          'data': {
            'feeAmounts': _page([
              {
                'id': 1,
                'class': 'Class Five',
                'amount': 500,
                'status': 'active',
              },
              {
                'id': 2,
                'class': 'Class Four',
                'amount': 400,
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
              {'id': 10, 'name': 'Class Four'},
            ],
            'years': [DateTime.now().year],
          },
        };
      }
      if (path.endsWith('/monthly-fees')) {
        final month = '${options.queryParameters['month'] ?? ''}';
        final year = '${options.queryParameters['year'] ?? ''}';
        final classId = '${options.queryParameters['class_id'] ?? ''}';
        final rows = <Map<String, dynamic>>[];
        if (classId == '9' && month == 'May' && year == '2026') {
          rows.addAll([
            {
              'id': 41,
              'student': 'Billed due',
              'class': 'Class Five',
              'month': 'May',
              'payment_year': 2026,
              'amount': 500,
              'discount': 0,
              'status': 'pending',
            },
            {
              'id': 42,
              'student': 'Mobile student 2',
              'class': 'Class Five',
              'month': 'May',
              'payment_year': 2026,
              'amount': 500,
              'discount': 0,
              'status': 'paid',
            },
            {
              'id': 45,
              'student': 'Paid student',
              'class': 'Class Five',
              'month': 'May',
              'payment_year': 2026,
              'amount': 500,
              'discount': 0,
              'status': 'paid',
            },
          ]);
        } else if (classId == '9' && month == 'June' && year == '2026') {
          rows.addAll([
            {
              'id': 43,
              'student': 'Mobile student 2',
              'class': 'Class Five',
              'month': 'June',
              'payment_year': 2026,
              'amount': 500,
              'discount': 0,
              'status': 'pending',
            },
            {
              'id': 44,
              'student': 'Billed due',
              'class': 'Class Five',
              'month': 'June',
              'payment_year': 2026,
              'amount': 500,
              'discount': 0,
              'status': 'paid',
            },
            {
              'id': 46,
              'student': 'Paid student',
              'class': 'Class Five',
              'month': 'June',
              'payment_year': 2026,
              'amount': 500,
              'discount': 0,
              'status': 'paid',
            },
          ]);
        }
        return {
          'success': true,
          'data': {'monthlyFees': _page(rows)},
        };
      }
      return {
        'success': true,
        'data': {
          'classes': [
            {'id': 9, 'name': 'Class Five'},
            {'id': 10, 'name': 'Class Four'},
          ],
          'years': [DateTime.now().year],
        },
      };
    });
    final provider = AdminUnpaidFeesProvider(service: _service(adapter));
    await provider.initialize();
    await provider.loadClasses();

    expect(provider.items, hasLength(3));
    final now = DateTime.now();
    const monthNames = [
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
    await provider.updateFilters(
      classId: '9',
      month: monthNames[now.month - 1],
      year: now.year,
    );
    expect(provider.items.map((fee) => fee.studentName), [
      'Mobile student 2',
      'Billed due',
    ]);

    await provider.updateFilters(classId: '9', month: 'May', year: 2026);
    expect(provider.items.map((fee) => fee.studentName), [
      'Billed due',
      'No fee student',
    ]);
    expect(provider.items.every((fee) => fee.month == 'May'), isTrue);
    expect(provider.items.every((fee) => fee.paymentYear == 2026), isTrue);
    expect(
      provider.items
          .firstWhere((fee) => fee.studentName == 'Billed due')
          .status,
      'unpaid',
    );
    expect(
      provider.items
          .firstWhere((fee) => fee.studentName == 'No fee student')
          .status,
      'unbilled',
    );
    expect(provider.totalDue, 1000);
    expect(
      adapter.requests.any(
        (request) =>
            request.path.endsWith('/monthly-fees/unpaid') &&
            request.queryParameters['class_id'] == '9' &&
            request.queryParameters['month'] == 'May' &&
            '${request.queryParameters['year']}' == '2026',
      ),
      isTrue,
    );

    await provider.updateFilters(classId: '9', month: 'June', year: 2026);
    expect(provider.items.map((fee) => fee.studentName), [
      'Mobile student 2',
      'No fee student',
    ]);

    await provider.updateFilters(classId: '9', month: 'May', year: 2025);
    expect(provider.items, hasLength(4));
    expect(provider.items.every((fee) => fee.month == 'May'), isTrue);
    expect(provider.items.every((fee) => fee.paymentYear == 2025), isTrue);
    expect(provider.items.every((fee) => fee.isPending), isTrue);

    await provider.updateFilters(classId: '10', month: null, year: null);
    expect(provider.items.single.studentName, 'Mobi student with fee');
  });

  test('dues for a month exclude students admitted later', () async {
    Map<String, dynamic> student(int id, String code, String name) => {
      'id': id,
      'student_id': code,
      'name': name,
      'roll_number': id,
      'class_name': 'Class Five',
    };
    final classStudents = [
      student(39, '47442007', 'Mobile student 2'),
      student(13, '63832375', 'Rakib Hasan'),
      student(14, '32060523', 'Nayeem Ahmed'),
      student(15, '79109995', 'Fahim Rahman'),
      student(21, '61020264', 'Dummy Student'),
      student(22, '93353443', 'Rahat Sarkar'),
      student(23, '94530200', 'Ekramul Hasan'),
      student(19, '14096214', 'Roki Hasan'),
      student(20, '14881827', 'Rumon Hasan'),
      student(37, '20611437', 'Chat User'),
    ];
    final adapter = _Adapter((options) {
      final path = options.path;
      if (path.contains('unpaid')) {
        final month = '${options.queryParameters['month'] ?? ''}';
        const later = {
          'Mobile student 2',
          'Chat User',
          'Dummy Student',
          'Rahat Sarkar',
        };
        final rows = [
          for (final item in classStudents)
            if (!(month == 'May' && later.contains(item['name'])) &&
                item['name'] != 'Rakib Hasan')
              {
                ...item,
                'class': 'Class Five',
                'fee_amount': 500,
                'status': 'unbilled',
                'monthly_fee_id': null,
                'joined_on': later.contains(item['name'])
                    ? '2026-12-21'
                    : '2026-01-01',
              },
        ];
        return {
          'success': true,
          'data': {
            'totalDue': rows.length * 500,
            'totalCount': rows.length,
            'students': _page(rows),
          },
        };
      }
      if (path.contains('students-by-class')) {
        return {'success': true, 'students': classStudents};
      }
      if (path.contains('/admissions')) {
        return {
          'success': true,
          'data': {
            'admissions': _page([
              for (final item in classStudents)
                {
                  'id': item['id'],
                  'student_name': item['name'],
                  'student_code': item['student_id'],
                  'admission_date':
                      const {
                        'Mobile student 2',
                        'Chat User',
                        'Dummy Student',
                        'Rahat Sarkar',
                      }.contains(item['name'])
                      ? '21 Dec 2026'
                      : '01 Jan 2026',
                },
            ]),
          },
        };
      }
      if (path.endsWith('/students')) {
        final status = '${options.queryParameters['status'] ?? ''}';
        return {
          'success': true,
          'data': {
            'students': _page([
              for (final item in classStudents)
                {
                  ...item,
                  'class': 'Class Five',
                  'left_on': status == 'left' && item['name'] == 'Rakib Hasan'
                      ? '2026-04-10'
                      : null,
                },
            ]),
          },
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
            'years': [DateTime.now().year],
          },
        };
      }
      if (path.endsWith('/monthly-fees')) {
        return {
          'success': true,
          'data': {'monthlyFees': _page(const [])},
        };
      }
      return {
        'success': true,
        'data': {
          'classes': [
            {'id': 9, 'name': 'Class Five'},
          ],
        },
      };
    });

    final provider = AdminUnpaidFeesProvider(service: _service(adapter));
    await provider.initialize();
    await provider.loadClasses();
    await provider.updateFilters(classId: '9', month: 'May', year: 2026);

    expect(provider.items.map((fee) => fee.studentName), [
      'Nayeem Ahmed',
      'Fahim Rahman',
      'Ekramul Hasan',
      'Roki Hasan',
      'Rumon Hasan',
    ]);
    expect(provider.totalDue, 2500);

    await provider.updateFilters(classId: '9', month: 'December', year: 2026);
    expect(
      provider.items.any((fee) => fee.studentName == 'Rakib Hasan'),
      isFalse,
    );
    expect(provider.items, hasLength(9));
    expect(provider.totalDue, 4500);
  });

  test(
    'dues use the student profile admission date when admission records differ',
    () async {
      Map<String, dynamic> student(int id, String code, String name) => {
        'id': id,
        'student_id': code,
        'name': name,
        'class_name': 'Class Five',
      };
      final classStudents = [
        student(39, '47442007', 'Mobile student 2'),
        student(37, '20611437', 'Chat User'),
        student(21, '61020264', 'Dummy Student'),
        student(14, '32060523', 'Nayeem Ahmed'),
        student(15, '79109995', 'Fahim Rahman'),
        student(23, '94530200', 'Ekramul Hasan'),
        student(19, '14096214', 'Roki Hasan'),
        student(20, '14881827', 'Rumon Hasan'),
      ];
      const december = {'Mobile student 2', 'Chat User', 'Dummy Student'};
      final adapter = _Adapter((options) {
        final path = options.path;
        if (path.contains('unpaid')) {
          final rows = [
            for (final item in classStudents)
              if (!december.contains(item['name']))
                {
                  ...item,
                  'class': 'Class Five',
                  'fee_amount': 500,
                  'status': 'unbilled',
                  'monthly_fee_id': null,
                },
          ];
          return {
            'success': true,
            'data': {'totalDue': rows.length * 500, 'students': _page(rows)},
          };
        }
        if (path.contains('students-by-class')) {
          return {'success': true, 'students': classStudents};
        }
        if (path.contains('/admissions')) {
          return {
            'success': true,
            'data': {
              'admissions': _page([
                for (final item in classStudents) ...[
                  {
                    'id': item['id'],
                    'student_name': item['name'],
                    'student_code': item['student_id'],
                    'admission_date': december.contains(item['name'])
                        ? '21 Dec 2026'
                        : '01 Jan 2026',
                  },
                  if (december.contains(item['name']))
                    {
                      'id': 100 + (item['id'] as int),
                      'student_name': item['name'],
                      'student_code': item['student_id'],
                      'admission_date': '01 Jan 2026',
                    },
                ],
              ]),
            },
          };
        }
        final detail = RegExp(r'/students/(\d+)$').firstMatch(path);
        if (detail != null) {
          final item = classStudents.firstWhere(
            (student) => '${student['id']}' == detail.group(1),
          );
          return {
            'success': true,
            'data': {
              'student': {
                ...item,
                'admission_date': december.contains(item['name'])
                    ? '21 Dec 2026'
                    : '01 Jan 2026',
              },
            },
          };
        }
        if (path.endsWith('/students')) {
          return {
            'success': true,
            'data': {
              'students': _page([
                for (final item in classStudents)
                  {...item, 'class': 'Class Five', 'left_on': null},
              ]),
            },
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
              'years': [DateTime.now().year],
            },
          };
        }
        if (path.endsWith('/monthly-fees')) {
          return {
            'success': true,
            'data': {'monthlyFees': _page(const [])},
          };
        }
        return {
          'success': true,
          'data': {
            'classes': [
              {'id': 9, 'name': 'Class Five'},
            ],
            'years': [DateTime.now().year],
          },
        };
      });

      final provider = AdminUnpaidFeesProvider(service: _service(adapter));
      await provider.initialize();
      await provider.loadClasses();
      await provider.updateFilters(classId: '9', month: 'May', year: 2026);

      expect(provider.items.map((fee) => fee.studentName), [
        'Nayeem Ahmed',
        'Fahim Rahman',
        'Ekramul Hasan',
        'Roki Hasan',
        'Rumon Hasan',
      ]);
      expect(provider.totalDue, 2500);
      expect(
        adapter.requests.any(
          (request) =>
              request.path.endsWith('/monthly-fees/unpaid') &&
              request.queryParameters['month'] == 'May' &&
              '${request.queryParameters['year']}' == '2026',
        ),
        isTrue,
      );
      expect(
        adapter.requests.any(
          (request) => request.path.endsWith('/admin/students/39'),
        ),
        isFalse,
      );
    },
  );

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

  test('student report starts from the student admission month', () async {
    final adapter = _Adapter((options) {
      final path = options.path;
      if (path.contains('student-report')) {
        return {
          'success': true,
          'message': null,
          'redirect_to': '/api/v1/admin/monthly-fees',
        };
      }
      if (path.endsWith('/monthly-fees/create')) {
        return {
          'success': true,
          'data': {
            'classes': [
              {'id': 9, 'name': 'Class Five'},
            ],
            'years': [DateTime.now().year],
          },
        };
      }
      if (path.contains('students-by-class')) {
        return {
          'success': true,
          'students': [
            {
              'id': 39,
              'student_id': '47442007',
              'name': 'Mobile student 2',
              'class_name': 'Class Five',
            },
          ],
        };
      }
      if (path.endsWith('/students/39')) {
        return {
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
      if (path.endsWith('/monthly-fees')) {
        return {
          'success': true,
          'data': {'monthlyFees': _page(const [])},
        };
      }
      return {'success': true, 'data': {}};
    });

    final report = await _service(
      adapter,
    ).getStudentFeeReport(studentId: '39', year: 2026);

    expect(report.rows.map((row) => row.month), ['December']);
    expect(report.rows.single.status, 'unpaid');
    expect(report.dueAmount, 500);
  });

  test('class report skips months before each admission', () async {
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
            {
              'id': 39,
              'student_id': '47442007',
              'name': 'Mobile student 2',
              'class_name': 'Class Five',
            },
            {
              'id': 14,
              'student_id': '32060523',
              'name': 'Nayeem Ahmed',
              'class_name': 'Class Five',
            },
          ],
        };
      }
      if (path.endsWith('/students')) {
        return {
          'success': true,
          'data': {
            'students': _page([
              {
                'id': 39,
                'student_id': '47442007',
                'name': 'Mobile student 2',
                'admission_date': null,
                'joined_on': '2026-12-21',
              },
              {
                'id': 14,
                'student_id': '32060523',
                'name': 'Nayeem Ahmed',
                'admission_date': null,
                'joined_on': '2026-01-01',
              },
            ]),
          },
        };
      }
      if (path.endsWith('/students/39')) {
        return {
          'success': true,
          'data': {
            'student': {
              'id': 39,
              'student_id': '47442007',
              'name': 'Mobile student 2',
              'admission_date': '21 Dec 2026',
            },
          },
        };
      }
      if (path.endsWith('/students/14')) {
        return {
          'success': true,
          'data': {
            'student': {
              'id': 14,
              'student_id': '32060523',
              'name': 'Nayeem Ahmed',
              'admission_date': '01 Jan 2026',
            },
          },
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
            'years': [DateTime.now().year],
          },
        };
      }
      if (path.endsWith('/monthly-fees')) {
        return {
          'success': true,
          'data': {'monthlyFees': _page(const [])},
        };
      }
      return {'success': true, 'data': {}};
    });

    final report = await _service(
      adapter,
    ).getClassFeeReport(classId: '9', year: 2026);

    final december = report.rows.firstWhere(
      (row) => row.label == 'Mobile student 2',
    );
    final january = report.rows.firstWhere(
      (row) => row.label == 'Nayeem Ahmed',
    );
    expect(december.raw['due_months'], 1);
    expect(january.raw['due_months'], 12);
    expect(december.dueAmount, 500);
    expect(january.dueAmount, 6000);
  });

  test(
    'server student report excludes unpaid months before joined_on',
    () async {
      final adapter = _Adapter((options) {
        final path = options.path;
        if (path.contains('student-report')) {
          return {
            'success': true,
            'data': {
              'student_name': 'Mobile student 2',
              'year': 2026,
              'due_amount': 6000,
              'total_amount': 6000,
              'months': [
                for (final month in const [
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
                ])
                  {
                    'month': month,
                    'amount': 500,
                    'due_amount': 500,
                    'status': 'unpaid',
                  },
              ],
            },
          };
        }
        if (path.endsWith('/students/39')) {
          return {
            'success': true,
            'data': {
              'student': {
                'id': 39,
                'name': 'Mobile student 2',
                'admission_date': null,
                'joined_on': '2026-12-21',
              },
            },
          };
        }
        return {'success': true, 'data': {}};
      });

      final report = await _service(
        adapter,
      ).getStudentFeeReport(studentId: '39', year: 2026);

      expect(report.rows.map((row) => row.month), ['December']);
      expect(report.dueAmount, 500);
      expect(
        adapter.requests.any(
          (request) =>
              RegExp(r'/admin/students/\d+$').hasMatch(request.path) &&
              !request.path.endsWith('/students/39'),
        ),
        isFalse,
      );
    },
  );

  test('monthly fee list hides pre-admission unpaid records', () async {
    final adapter = _Adapter((options) {
      if (options.path.endsWith('/monthly-fees')) {
        return {
          'success': true,
          'data': {
            'monthlyFees': _page([
              {
                'id': 1,
                'student': 'Mobile student 2',
                'class': 'Class Five',
                'month': 'January',
                'payment_year': 2026,
                'amount': 500,
                'status': 'pending',
                'before_admission': true,
              },
              {
                'id': 2,
                'student': 'Mobile student 2',
                'class': 'Class Five',
                'month': 'December',
                'payment_year': 2026,
                'amount': 500,
                'status': 'pending',
                'before_admission': false,
              },
            ]),
          },
        };
      }
      return {'success': true, 'data': {}};
    });

    final provider = AdminMonthlyFeesProvider(service: _service(adapter));
    await provider.initialize();

    expect(provider.fees.map((fee) => fee.month), ['December']);
  });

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
                'date': '05 Dec 2026',
                'amount': 150,
              },
              {
                'id': 2,
                'student_name': 'Karim',
                'class_name': 'Class Four',
                'date': '05 Nov 2026',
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

  test('unpaid dues send scope=all for every unpaid month', () async {
    final adapter = _Adapter(
      (_) => {
        'success': true,
        'data': {
          'scope': 'all',
          'totalDue': 1500,
          'students': _page([
            {
              'id': 39,
              'name': 'Mobile student 2',
              'class': 'Class Five',
              'month': 'November',
              'year': 2026,
              'amount': 500,
              'discount': 0,
              'status': 'unbilled',
            },
            {
              'id': 39,
              'name': 'Mobile student 2',
              'class': 'Class Five',
              'month': 'December',
              'year': 2026,
              'amount': 500,
              'discount': 0,
              'status': 'unbilled',
            },
          ]),
        },
      },
    );

    final page = await _service(adapter).getUnpaidFees(scope: 'all');

    expect(adapter.requests.single.queryParameters['scope'], 'all');
    expect(page.items, hasLength(2));
    expect(page.totalDue, 1500);
  });

  test('collected fees parse monthly admission and other rows', () async {
    final adapter = _Adapter(
      (_) => {
        'success': true,
        'data': {
          'monthlyFeeCollected': 1700,
          'admissionFees': 2200,
          'otherFees': 400,
          'totalCollected': 4300,
          'items': {
            'current_page': 1,
            'last_page': 1,
            'data': [
              {
                'id': 20,
                'source': 'monthly',
                'student': 'Student with progress',
                'class': 'Class Four',
                'month': 'December',
                'year': 2026,
                'amount': 400,
                'date': '2026-12-24',
              },
              {
                'id': 8,
                'source': 'admission',
                'student': 'New student',
                'amount': 2200,
                'date': '2026-12-10',
              },
              {
                'id': 15,
                'source': 'other',
                'student': 'Mobile student 2',
                'amount': 400,
                'date': '2026-12-22',
              },
            ],
          },
        },
      },
    );

    final page = await _service(
      adapter,
    ).getCollectedFees(month: 'December', year: 2026);

    expect(adapter.requests.single.path, '/admin/fees/collected');
    expect(adapter.requests.single.queryParameters['month'], 'December');
    expect(adapter.requests.single.queryParameters['year'], 2026);
    expect(page.totalCollected, 4300);
    expect(page.monthlyFeeCollected, 1700);
    expect(page.admissionFees, 2200);
    expect(page.otherFees, 400);
    expect(page.items.map((item) => item.source), [
      'monthly',
      'admission',
      'other',
    ]);
  });

  test('collected fees read pagination beside the items list', () {
    final page = AdminCollectedFeePage.fromPayload({
      'items': [
        {
          'id': 20,
          'source': 'monthly',
          'student': 'Student with progress',
          'amount': 400,
          'month': 'December',
          'year': 2026,
        },
      ],
      'totalCollected': 4300,
      'totalCount': 12,
      'pagination': {
        'current_page': 1,
        'last_page': 2,
        'next_page_url':
            'https://example.test/api/v1/admin/fees/collected?page=2',
      },
    });

    expect(page.items, hasLength(1));
    expect(page.totalCollected, 4300);
    expect(page.page, 1);
    expect(page.lastPage, 2);
    expect(page.hasMore, isTrue);
  });

  test('collected fees keep paging while totalCount exceeds loaded rows', () {
    final page = AdminCollectedFeePage.fromPayload({
      'items': [
        {'id': 20, 'source': 'monthly', 'amount': 400},
      ],
      'totalCollected': 8900,
      'totalCount': 24,
      'pagination': {'page': 1},
    });

    expect(page.totalCount, 24);
    expect(page.hasMore, isTrue);
  });
}
