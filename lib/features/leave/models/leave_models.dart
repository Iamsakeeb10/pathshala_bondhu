import '../../admin/models/admin_form_models.dart';
import '../../admin/models/admin_json.dart';

class LeaveTypeInfo {
  final String id;
  final String name;
  final int? daysPerYear;
  final int? used;
  final int? remaining;
  final Map<String, dynamic> raw;

  const LeaveTypeInfo({
    required this.id,
    required this.name,
    this.daysPerYear,
    this.used,
    this.remaining,
    this.raw = const {},
  });

  factory LeaveTypeInfo.fromJson(Map<String, dynamic> json) {
    return LeaveTypeInfo(
      id: AdminJson.idOf(json),
      name:
          AdminJson.firstString(json, const [
            'name',
            'leave_type_name',
            'title',
          ]) ??
          '',
      daysPerYear: AdminJson.integer(
        json['days_per_year'] ?? json['allowed_days'] ?? json['total_days'],
      ),
      used: AdminJson.integer(json['used'] ?? json['used_days']),
      remaining: AdminJson.integer(json['remaining'] ?? json['remaining_days']),
      raw: json,
    );
  }

  AdminOption toOption() => AdminOption(id: id, label: name, raw: raw);
}

class LeaveApplicationInfo {
  final String id;
  final String? leaveTypeId;
  final String? leaveTypeName;
  final String? studentId;
  final String? studentName;
  final String? startDate;
  final String? endDate;
  final String? reason;
  final String status;
  final Map<String, dynamic> raw;

  const LeaveApplicationInfo({
    required this.id,
    this.leaveTypeId,
    this.leaveTypeName,
    this.studentId,
    this.studentName,
    this.startDate,
    this.endDate,
    this.reason,
    required this.status,
    this.raw = const {},
  });

  factory LeaveApplicationInfo.fromJson(Map<String, dynamic> json) {
    final type = json['leave_type'] is Map
        ? AdminJson.map(json['leave_type'])
        : const <String, dynamic>{};
    final student = json['student'] is Map
        ? AdminJson.map(json['student'])
        : const <String, dynamic>{};
    final merged = {...type, ...student, ...json};
    return LeaveApplicationInfo(
      id: AdminJson.idOf(json),
      leaveTypeId: AdminJson.firstString(merged, const [
        'leave_type_id',
        'leave_type',
      ]),
      leaveTypeName: AdminJson.firstString(merged, const [
        'leave_type_name',
        'type_name',
        'name',
      ]),
      studentId: AdminJson.firstString(merged, const ['student_id']),
      studentName: AdminJson.firstString(merged, const [
        'student_name',
        'student',
      ]),
      startDate: AdminJson.firstString(merged, const [
        'start_date',
        'from_date',
      ]),
      endDate: AdminJson.firstString(merged, const ['end_date', 'to_date']),
      reason: AdminJson.firstString(merged, const ['reason', 'remarks']),
      status: AdminJson.firstString(merged, const ['status']) ?? 'pending',
      raw: json,
    );
  }

  bool get isPending => status.toLowerCase() == 'pending';
}

class LeaveCollection {
  final List<LeaveTypeInfo> types;
  final List<LeaveApplicationInfo> leaves;
  final Map<String, dynamic> raw;

  const LeaveCollection({
    this.types = const [],
    this.leaves = const [],
    this.raw = const {},
  });

  factory LeaveCollection.fromJson(dynamic payload) {
    final root = AdminJson.map(payload);
    final typesRaw = AdminJson.firstValue(root, const [
      'types',
      'leave_types',
      'leaveTypes',
    ]);
    final leavesRaw = AdminJson.firstValue(root, const [
      'leaves',
      'applications',
      'records',
      'items',
      'data',
    ]);
    final types = typesRaw is List
        ? typesRaw
              .whereType<Map>()
              .map((e) => LeaveTypeInfo.fromJson(AdminJson.map(e)))
              .toList(growable: false)
        : const <LeaveTypeInfo>[];
    final leaves = leavesRaw is List
        ? leavesRaw
              .whereType<Map>()
              .map((e) => LeaveApplicationInfo.fromJson(AdminJson.map(e)))
              .toList(growable: false)
        : root.isNotEmpty
        ? [LeaveApplicationInfo.fromJson(root)]
        : const <LeaveApplicationInfo>[];
    return LeaveCollection(types: types, leaves: leaves, raw: root);
  }
}
