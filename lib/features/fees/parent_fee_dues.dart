import '../auth/data/models/parent_models.dart';
import 'data/models/fees_models.dart';

/// English month names used by `GET /v1/student/fees/monthly`.
const List<String> kParentFeeMonths = [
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

/// One month shown on the parent fees screens, with the amount to display.
class ParentFeeMonth {
  final MonthlyFee fee;
  final int amount;

  const ParentFeeMonth({required this.fee, required this.amount});

  String get monthName => fee.monthName;
  bool get isPaid => fee.isPaid;
}

/// Paid and due months for one child after joining-date and calendar filters.
class ParentFeeSummary {
  final List<ParentFeeMonth> months;

  const ParentFeeSummary({required this.months});

  List<ParentFeeMonth> get unpaid =>
      months.where((month) => !month.isPaid).toList();

  List<ParentFeeMonth> get paid =>
      months.where((month) => month.isPaid).toList();

  int get unpaidCount => unpaid.length;

  int get dueAmount =>
      unpaid.fold<int>(0, (total, month) => total + month.amount);
}

/// Parses API dates such as `2026-12-10` and `2026-12-10T05:49:23.000000Z`.
DateTime? parseParentFeeDate(String? value) {
  final text = (value ?? '').trim();
  if (text.isEmpty || text.toLowerCase() == 'null') return null;
  final parsed = DateTime.tryParse(text);
  if (parsed == null) return null;
  return DateTime(parsed.year, parsed.month, parsed.day);
}

/// Month index `0`–`11` for an English month name or number.
int parentFeeMonthIndex(String? monthName) {
  final text = (monthName ?? '').trim().toLowerCase();
  if (text.isEmpty) return -1;
  for (var i = 0; i < kParentFeeMonths.length; i++) {
    if (kParentFeeMonths[i].toLowerCase() == text) return i;
  }
  final number = int.tryParse(text);
  if (number != null && number >= 1 && number <= 12) return number - 1;
  return -1;
}

/// Class name key from parent `class_info` (`Class Four (Roll: 77)`).
String parentFeeClassKey(String? classInfo) {
  final text = (classInfo ?? '').trim();
  if (text.isEmpty) return '';
  return text.split(RegExp(r'\s*\(')).first.trim().toLowerCase();
}

/// Joining date used for monthly dues.
///
/// API.md: monthly fees are owed from `joined_on` (admission date, or the day
/// the student was added). Parent student rows currently send `created_at`
/// when `joined_on` is absent.
DateTime? parentFeeJoinedOn({StudentInfo? student, ChildFees? child}) {
  return parseParentFeeDate(student?.joinedOn) ??
      parseParentFeeDate(child?.joinedOn) ??
      parseParentFeeDate(student?.admissionDate) ??
      parseParentFeeDate(student?.createdAt);
}

DateTime? parentFeeLeftOn({StudentInfo? student, ChildFees? child}) {
  return parseParentFeeDate(student?.leftOn) ??
      parseParentFeeDate(child?.leftOn);
}

/// Class monthly fees inferred from paid months and any fee fields in the
/// parent fees payload. Unpaid rows currently send `paid_amount: 0`.
Map<String, int> parentClassFeesFrom(Iterable<ChildFees> children) {
  final fees = <String, int>{};
  for (final child in children) {
    final key = parentFeeClassKey(child.classInfo);
    final listed = child.monthlyFee ?? 0;
    if (key.isNotEmpty && listed > 0) {
      fees[key] = listed;
    }
    for (final month in child.monthlyBreakdown) {
      final billed = month.feeAmount ?? month.dueAmount ?? 0;
      if (key.isNotEmpty && billed > 0) {
        fees.putIfAbsent(key, () => billed);
      }
      if (key.isNotEmpty && month.isPaid && month.paidAmount > 0) {
        fees[key] = month.paidAmount;
      }
    }
  }
  return fees;
}

bool _outsideEnrollment({
  required DateTime? joinedOn,
  required DateTime? leftOn,
  required int year,
  required int monthIndex,
}) {
  final periodStart = DateTime(year, monthIndex + 1, 1);
  final periodEnd = DateTime(year, monthIndex + 2, 0);
  if (joinedOn != null && joinedOn.isAfter(periodEnd)) return true;
  if (leftOn != null && leftOn.isBefore(periodStart)) return true;
  return false;
}

int _dueAmount(MonthlyFee month, int classFee) {
  if ((month.dueAmount ?? 0) > 0) return month.dueAmount!;
  if ((month.feeAmount ?? 0) > 0) return month.feeAmount!;
  if (month.paidAmount > 0) return month.paidAmount;
  return classFee;
}

int _lastDueMonth(int year, DateTime now) {
  if (year < now.year) return 12;
  if (year == now.year) return now.month;
  return 0;
}

/// Builds the months a parent should see for [child] in [year].
///
/// Months before the joining month, after leaving, and in the future are
/// omitted unless that month is already paid.
ParentFeeSummary summarizeParentFees({
  required ChildFees child,
  StudentInfo? student,
  required int year,
  DateTime? now,
  Map<String, int> classFees = const {},
}) {
  final today = now ?? DateTime.now();
  final joinedOn = parentFeeJoinedOn(student: student, child: child);
  final leftOn = parentFeeLeftOn(student: student, child: child);
  final lastDueMonth = _lastDueMonth(year, today);
  final classKey = parentFeeClassKey(child.classInfo).isNotEmpty
      ? parentFeeClassKey(child.classInfo)
      : parentFeeClassKey(student?.classInfo.name);
  final classFee = classFees[classKey] ?? child.monthlyFee ?? 0;
  final months = <ParentFeeMonth>[];

  for (final fee in child.monthlyBreakdown) {
    final index = parentFeeMonthIndex(fee.monthName);
    if (fee.isPaid) {
      months.add(ParentFeeMonth(fee: fee, amount: fee.paidAmount));
      continue;
    }
    if (index < 0 || index >= lastDueMonth) continue;
    if (_outsideEnrollment(
      joinedOn: joinedOn,
      leftOn: leftOn,
      year: year,
      monthIndex: index,
    )) {
      continue;
    }
    months.add(ParentFeeMonth(fee: fee, amount: _dueAmount(fee, classFee)));
  }

  return ParentFeeSummary(months: months);
}

/// Finds the parent student row that belongs to a fees child record.
StudentInfo? studentForFeeChild(
  ChildFees child,
  Iterable<StudentInfo> students,
) {
  for (final student in students) {
    if (child.studentId == student.studentId ||
        child.studentId == student.id.toString() ||
        child.studentId == student.userId) {
      return student;
    }
  }
  return null;
}
