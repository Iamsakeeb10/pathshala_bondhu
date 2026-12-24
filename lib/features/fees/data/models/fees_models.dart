int _asInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}

int? _asNullableInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}

String? _asNullableString(dynamic value) {
  if (value == null) return null;
  final text = value.toString().trim();
  if (text.isEmpty || text.toLowerCase() == 'null') return null;
  return text;
}

/// Fees response model
class FeesResponse {
  final String parentName;
  final String schoolName;
  final int totalStudents;
  final int academicYear;
  final List<ChildFees> childrenFees;

  FeesResponse({
    required this.parentName,
    required this.schoolName,
    required this.totalStudents,
    required this.academicYear,
    required this.childrenFees,
  });

  factory FeesResponse.fromJson(Map<String, dynamic> json) {
    return FeesResponse(
      parentName: json['parent_name']?.toString() ?? '',
      schoolName: json['school_name']?.toString() ?? '',
      totalStudents: _asInt(json['total_students']),
      academicYear: _asInt(json['academic_year']),
      childrenFees: (json['children_fees'] as List? ?? const [])
          .map((item) => ChildFees.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ChildFees {
  final String studentName;
  final String studentId;
  final String classInfo;
  final int totalPaidYear;
  final List<MonthlyFee> monthlyBreakdown;
  final String? joinedOn;
  final String? leftOn;
  final int? monthlyFee;

  ChildFees({
    required this.studentName,
    required this.studentId,
    required this.classInfo,
    required this.totalPaidYear,
    required this.monthlyBreakdown,
    this.joinedOn,
    this.leftOn,
    this.monthlyFee,
  });

  factory ChildFees.fromJson(Map<String, dynamic> json) {
    return ChildFees(
      studentName: json['student_name']?.toString() ?? '',
      studentId: json['student_id']?.toString() ?? '',
      classInfo: json['class_info']?.toString() ?? '',
      totalPaidYear: _asInt(json['total_paid_year']),
      monthlyBreakdown: (json['monthly_breakdown'] as List? ?? const [])
          .map((item) => MonthlyFee.fromJson(item as Map<String, dynamic>))
          .toList(),
      joinedOn: _asNullableString(json['joined_on'] ?? json['joinedOn']),
      leftOn: _asNullableString(json['left_on'] ?? json['leftOn']),
      monthlyFee: _asNullableInt(
        json['monthly_fee'] ??
            json['fee_amount'] ??
            json['monthly_fee_amount'] ??
            json['class_fee'],
      ),
    );
  }
}

class MonthlyFee {
  final String monthName;
  final int paidAmount;
  final String status;
  final int? feeAmount;
  final int? dueAmount;

  MonthlyFee({
    required this.monthName,
    required this.paidAmount,
    required this.status,
    this.feeAmount,
    this.dueAmount,
  });

  factory MonthlyFee.fromJson(Map<String, dynamic> json) {
    return MonthlyFee(
      monthName: json['month_name']?.toString() ?? '',
      paidAmount: _asInt(json['paid_amount']),
      status: json['status']?.toString() ?? '',
      feeAmount: _asNullableInt(
        json['fee_amount'] ??
            json['amount'] ??
            json['monthly_fee'] ??
            json['monthly_fee_amount'],
      ),
      dueAmount: _asNullableInt(json['due_amount'] ?? json['unpaid_amount']),
    );
  }

  bool get isPaid =>
      status.toLowerCase().contains('paid') &&
      !status.toLowerCase().contains('unpaid');
}
