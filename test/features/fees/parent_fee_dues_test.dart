import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/features/auth/data/models/parent_models.dart';
import 'package:pathshala_bondhu/features/fees/data/models/fees_models.dart';
import 'package:pathshala_bondhu/features/fees/parent_fee_dues.dart';

StudentInfo _student({
  required String studentId,
  required String createdAt,
  String className = 'Class Four',
  String? joinedOn,
  String? leftOn,
}) {
  return StudentInfo(
    id: 42,
    schoolId: '3',
    userId: '80',
    parentId: '21',
    studentId: studentId,
    classId: '10',
    academicSessionId: '4',
    rollNo: '77',
    createdAt: createdAt,
    updatedAt: createdAt,
    joinedOn: joinedOn,
    leftOn: leftOn,
    classInfo: ClassInfo(
      id: 10,
      schoolId: '3',
      name: className,
      numericValue: '4',
      createdAt: '2026-01-30',
      updatedAt: '2026-01-30',
    ),
    academicSession: AcademicSession(
      id: 4,
      schoolId: '3',
      title: '2026',
      isCurrent: '1',
      createdAt: '2026-01-30',
      updatedAt: '2026-01-30',
    ),
  );
}

ChildFees _childFees({
  required String studentId,
  required String classInfo,
  required List<MonthlyFee> months,
  int totalPaidYear = 0,
  int? monthlyFee,
}) {
  return ChildFees(
    studentName: 'Student',
    studentId: studentId,
    classInfo: classInfo,
    totalPaidYear: totalPaidYear,
    monthlyBreakdown: months,
    monthlyFee: monthlyFee,
  );
}

List<MonthlyFee> _year({int paidDecember = 0}) {
  return [
    for (final month in kParentFeeMonths)
      MonthlyFee(
        monthName: month,
        paidAmount: month == 'December' ? paidDecember : 0,
        status: month == 'December' && paidDecember > 0 ? 'Paid' : 'Unpaid',
      ),
  ];
}

void main() {
  final now = DateTime(2026, 12, 24);

  test('months before the joining month are not due', () {
    final child = _childFees(
      studentId: '27396764',
      classInfo: 'Class Four (Roll: 77)',
      months: _year(),
      monthlyFee: 400,
    );
    final summary = summarizeParentFees(
      child: child,
      student: _student(
        studentId: '27396764',
        createdAt: '2026-12-23T12:22:02.000000Z',
      ),
      year: 2026,
      now: now,
      classFees: parentClassFeesFrom([child]),
    );

    expect(summary.unpaidCount, 1);
    expect(summary.unpaid.single.monthName, 'December');
    expect(summary.dueAmount, 400);
    expect(summary.paid, isEmpty);
  });

  test('joined_on is preferred over created_at', () {
    final child = _childFees(
      studentId: '27396764',
      classInfo: 'Class Four (Roll: 77)',
      months: _year(),
    );
    final summary = summarizeParentFees(
      child: child,
      student: _student(
        studentId: '27396764',
        createdAt: '2026-12-23T12:22:02.000000Z',
        joinedOn: '2026-11-02',
      ),
      year: 2026,
      now: now,
      classFees: const {'class four': 400},
    );

    expect(summary.unpaid.map((month) => month.monthName), [
      'November',
      'December',
    ]);
    expect(summary.dueAmount, 800);
  });

  test('paid class fee is reused for unpaid months of the same class', () {
    final paidSibling = _childFees(
      studentId: '36991968',
      classInfo: 'Class Four (Roll: 66)',
      months: _year(paidDecember: 400),
      totalPaidYear: 400,
    );
    final unpaidChild = _childFees(
      studentId: '27396764',
      classInfo: 'Class Four (Roll: 77)',
      months: _year(),
    );
    final classFees = parentClassFeesFrom([paidSibling, unpaidChild]);
    final summary = summarizeParentFees(
      child: unpaidChild,
      student: _student(
        studentId: '27396764',
        createdAt: '2026-12-23T12:22:02.000000Z',
      ),
      year: 2026,
      now: now,
      classFees: classFees,
    );

    expect(classFees['class four'], 400);
    expect(summary.unpaidCount, 1);
    expect(summary.dueAmount, 400);
  });

  test('paid months stay visible and future months are not due', () {
    final child = _childFees(
      studentId: '61020264',
      classInfo: 'Class Five (Roll: 55)',
      months: _year(paidDecember: 500),
      totalPaidYear: 500,
    );
    final summary = summarizeParentFees(
      child: child,
      student: _student(
        studentId: '61020264',
        createdAt: '2026-12-10T05:49:23.000000Z',
        className: 'Class Five',
      ),
      year: 2026,
      now: now,
      classFees: parentClassFeesFrom([child]),
    );

    expect(summary.unpaidCount, 0);
    expect(summary.dueAmount, 0);
    expect(summary.paid.single.monthName, 'December');
    expect(summary.paid.single.amount, 500);
  });

  test('a year before joining has no due months', () {
    final child = _childFees(
      studentId: '27396764',
      classInfo: 'Class Four (Roll: 77)',
      months: _year(),
    );
    final summary = summarizeParentFees(
      child: child,
      student: _student(
        studentId: '27396764',
        createdAt: '2026-12-23T12:22:02.000000Z',
      ),
      year: 2025,
      now: now,
      classFees: const {'class four': 400},
    );

    expect(summary.unpaidCount, 0);
    expect(summary.dueAmount, 0);
  });
}
