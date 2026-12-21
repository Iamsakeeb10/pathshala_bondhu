import '../../../core/network/api_endpoints.dart';
import '../../admin/data/services/admin_api_helper.dart';
import '../models/leave_models.dart';

/// Teacher and parent leave calls.
class LeaveService {
  final AdminApiHelper _api;

  LeaveService({AdminApiHelper? api}) : _api = api ?? AdminApiHelper();

  Future<LeaveCollection> getTeacherLeaves() async {
    final payload = await _api.get(ApiEndpoints.teacherLeaves);
    return LeaveCollection.fromJson(payload);
  }

  Future<void> applyTeacherLeave({
    String? leaveTypeId,
    required String startDate,
    required String endDate,
    required String reason,
  }) async {
    await _api.postJson(
      ApiEndpoints.teacherLeaves,
      data: {
        if ((leaveTypeId ?? '').isNotEmpty)
          'leave_type_id': _idValue(leaveTypeId!),
        'start_date': startDate,
        'end_date': endDate,
        'reason': reason,
      },
    );
  }

  Future<void> cancelTeacherLeave(String leaveId) async {
    await _api.postJson(ApiEndpoints.teacherLeaveCancel(leaveId));
  }

  Future<LeaveCollection> getChildLeaves() async {
    final payload = await _api.get(ApiEndpoints.studentLeaves);
    return LeaveCollection.fromJson(payload);
  }

  Future<void> applyChildLeave({
    required String studentId,
    String? leaveTypeId,
    required String startDate,
    required String endDate,
    required String reason,
  }) async {
    await _api.postJson(
      ApiEndpoints.studentLeaves,
      data: {
        'student_id': _idValue(studentId),
        if ((leaveTypeId ?? '').isNotEmpty)
          'leave_type_id': _idValue(leaveTypeId!),
        'start_date': startDate,
        'end_date': endDate,
        'reason': reason,
      },
    );
  }

  Future<void> cancelChildLeave(String leaveId) async {
    await _api.postJson(ApiEndpoints.studentLeaveCancel(leaveId));
  }

  dynamic _idValue(String id) {
    final numeric = int.tryParse(id);
    if (numeric != null) return numeric;
    return id;
  }
}
