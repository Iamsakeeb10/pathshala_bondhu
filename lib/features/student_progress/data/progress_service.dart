import '../../../core/network/api_endpoints.dart';
import '../../admin/data/services/admin_api_helper.dart';
import '../models/progress_models.dart';

/// Teacher, parent, and shared student-progress calls.
class ProgressService {
  final AdminApiHelper _api;

  ProgressService({AdminApiHelper? api}) : _api = api ?? AdminApiHelper();

  Future<TeacherProgressSheet> getTeacherSheet({
    required int classId,
    String? date,
  }) async {
    final payload = await _api.get(
      ApiEndpoints.teacherProgress,
      queryParameters: {
        'class_id': classId,
        if (date != null && date.isNotEmpty) 'date': date,
      },
    );
    return TeacherProgressSheet.fromJson(payload);
  }

  Future<String> saveTeacherRatings({
    required String date,
    required List<Map<String, dynamic>> entries,
  }) async {
    final payload = await _api.postJson(
      ApiEndpoints.teacherProgress,
      data: {'date': date, 'entries': entries},
    );
    if (payload is Map) {
      final message = payload['message']?.toString().trim();
      if (message != null && message.isNotEmpty) return message;
    }
    return 'Progress saved.';
  }

  Future<ParentProgressResponse> getParentProgress({
    String period = 'day',
    String? date,
    int? studentId,
  }) async {
    final payload = await _api.get(
      ApiEndpoints.studentProgress,
      queryParameters: {
        'period': period,
        if (date != null && date.isNotEmpty) 'date': date,
        if (studentId != null) 'student_id': studentId,
      },
    );
    return ParentProgressResponse.fromJson(payload);
  }

  Future<ProgressToppersResponse> getToppers({
    String? period,
    String? date,
    int? classId,
  }) async {
    final payload = await _api.get(
      ApiEndpoints.progressToppers,
      queryParameters: {
        if (period != null && period.isNotEmpty) 'period': period,
        if (date != null && date.isNotEmpty) 'date': date,
        if (classId != null) 'class_id': classId,
      },
    );
    return ProgressToppersResponse.fromJson(payload);
  }

  Future<AdminProgressList> getAdminProgress({
    String period = 'day',
    String? date,
    String? classId,
    int page = 1,
  }) async {
    final payload = await _api.get(
      ApiEndpoints.adminStudentProgress,
      queryParameters: {
        'period': period,
        if (date != null && date.isNotEmpty) 'date': date,
        if (classId != null && classId.isNotEmpty) 'class_id': classId,
        'page': page,
      },
    );
    return AdminProgressList.fromJson(payload, page: page);
  }

  Future<AdminStudentProgressDetail> getAdminStudentProgress({
    required String studentId,
    String period = 'month',
    String? date,
  }) async {
    final payload = await _api.get(
      ApiEndpoints.adminStudentProgressDetail(studentId),
      queryParameters: {
        'period': period,
        if (date != null && date.isNotEmpty) 'date': date,
      },
    );
    return AdminStudentProgressDetail.fromJson(payload);
  }
}
