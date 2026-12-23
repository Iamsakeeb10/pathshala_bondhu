import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../routines/data/models/teacher_routine_model.dart';
import '../../../teacher_attendance/data/models/teacher_attendance_models.dart';
import '../models/teacher_diary_model.dart';

class TeacherDiaryRepository {
  final DioClient _dioClient;

  TeacherDiaryRepository({DioClient? dioClient})
    : _dioClient = dioClient ?? DioClient();

  Future<PaginatedDiaryResponse> fetchDiaries({
    int page = 1,
    int? classId,
    int? academicSessionId,
    String? status,
    String? fromDate,
    String? toDate,
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.teacherDiaries,
        queryParameters: {
          'page': page,
          if (classId != null) 'class_id': classId,
          if (academicSessionId != null)
            'academic_session_id': academicSessionId,
          if ((status ?? '').isNotEmpty) 'status': status,
          if ((fromDate ?? '').isNotEmpty) 'from_date': fromDate,
          if ((toDate ?? '').isNotEmpty) 'to_date': toDate,
        },
      );

      if (response.statusCode == 200) {
        return PaginatedDiaryResponse.fromJson(response.data);
      }
      throw Exception('Failed to load diaries');
    } on DioException catch (e) {
      throw Exception(_extractError(e, 'Failed to fetch diaries'));
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  Future<TeacherDiary> getDiary(int id) async {
    try {
      final response = await _dioClient.get(
        '${ApiEndpoints.teacherDiaries}/$id',
      );
      if (response.statusCode == 200) {
        // Assuming response structure: { "data": { ...diary_object... } } or just the object
        // Standard REST often returns object directly or wrapped in data
        // Based on list response wrapping in data, detailed response likely wraps in data too.
        // If not, we might need a adjust.
        // Let's assume response.data['data'] if wrapper exists, or response.data if direct.
        // To be safe, let's look at the list response. It clearly uses "data" wrapper for list.
        // Usually single item entry isn't wrapped or is wrapped in "data".
        // I will act defensively.
        final json =
            response.data['diary'] ?? response.data['data'] ?? response.data;
        return TeacherDiary.fromJson(json);
      }
      throw Exception('Failed to fetch diary details');
    } on DioException catch (e) {
      throw Exception(_extractError(e, 'Failed to fetch diary'));
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  Future<void> createDiary(Map<String, dynamic> diaryData) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.teacherDiaries,
        data: diaryData,
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(response.data['message'] ?? 'Failed to create diary');
      }
    } on DioException catch (e) {
      throw Exception(_extractError(e, 'Failed to create diary'));
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  Future<void> updateDiary(int id, Map<String, dynamic> diaryData) async {
    try {
      final response = await _dioClient.put(
        '${ApiEndpoints.teacherDiaries}/$id',
        data: diaryData,
      );

      if (response.statusCode != 200) {
        throw Exception(response.data['message'] ?? 'Failed to update diary');
      }
    } on DioException catch (e) {
      throw Exception(_extractError(e, 'Failed to update diary'));
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  Future<void> deleteDiary(int id) async {
    try {
      final response = await _dioClient.delete(
        '${ApiEndpoints.teacherDiaries}/$id',
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception(response.data['message'] ?? 'Failed to delete diary');
      }
    } on DioException catch (e) {
      throw Exception(_extractError(e, 'Failed to delete diary'));
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  Future<DiaryOptions> fetchDiaryOptions() async {
    try {
      final response = await _dioClient.get(ApiEndpoints.teacherDiaryOptions);
      if (response.statusCode == 200 && response.data is Map) {
        return DiaryOptions.fromJson(
          Map<String, dynamic>.from(response.data as Map),
        );
      }
      throw Exception('Failed to load diary options');
    } on DioException catch (e) {
      throw Exception(_extractError(e, 'Failed to load diary options'));
    }
  }

  Future<List<TeacherClass>> fetchClasses() async {
    try {
      final response = await _dioClient.get(ApiEndpoints.teacherClasses);
      if (response.statusCode == 200 && response.data['classes'] != null) {
        return (response.data['classes'] as List)
            .map((json) => TeacherClass.fromJson(json))
            .toList();
      }
      return [];
    } catch (e) {
      throw Exception('Failed to fetch classes: $e');
    }
  }

  Future<List<TeacherAcademicSession>> fetchAcademicSessions() async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.teacherAcademicSessions,
      );
      if (response.statusCode == 200 && response.data['sessions'] != null) {
        return (response.data['sessions'] as List)
            .map((json) => TeacherAcademicSession.fromJson(json))
            .toList();
      }
      return [];
    } catch (e) {
      throw Exception('Failed to fetch sessions: $e');
    }
  }

  Future<List<DiarySubject>> fetchSubjects() async {
    try {
      final response = await _dioClient.get(ApiEndpoints.subjects);
      if (response.statusCode == 200) {
        final data = response.data;
        final dynamic raw = data is Map
            ? (data['subjects'] ?? data['data'] ?? const [])
            : data;
        if (raw is List) {
          final subjects = <DiarySubject>[];
          for (final item in raw) {
            if (item is! Map) continue;
            try {
              final subject = DiarySubject.fromJson(
                Map<String, dynamic>.from(item),
              );
              if (subject.id > 0 && subject.name.trim().isNotEmpty) {
                subjects.add(subject);
              }
            } catch (_) {
              continue;
            }
          }
          if (subjects.isNotEmpty) return subjects;
        }
      }
    } catch (_) {}

    return _fetchSubjectsFromRoutines();
  }

  Future<List<DiarySubject>> _fetchSubjectsFromRoutines() async {
    try {
      final response = await _dioClient.get(ApiEndpoints.teacherRoutines);
      if (response.statusCode != 200) return [];

      final responseData = response.data;
      if (responseData is! Map) return [];
      final routinesJson = responseData['routines'];
      if (routinesJson is! List) return [];

      final uniqueSubjects = <int, DiarySubject>{};
      for (final json in routinesJson) {
        if (json is! Map) continue;
        try {
          final routine = TeacherRoutine.fromJson(
            Map<String, dynamic>.from(json),
          );
          final subject = routine.subject;
          if (subject != null) {
            uniqueSubjects[subject.id] = DiarySubject(
              id: subject.id,
              name: subject.name,
              code: subject.code,
            );
          }
        } catch (_) {
          continue;
        }
      }
      return uniqueSubjects.values.toList();
    } catch (_) {
      return [];
    }
  }

  String _extractError(DioException e, String fallback) {
    final data = e.response?.data;
    if (data is Map) {
      final errors = data['errors'];
      if (errors is Map) {
        for (final value in errors.values) {
          if (value is List && value.isNotEmpty && value.first != null) {
            return value.first.toString();
          }
          if (value is String && value.isNotEmpty) return value;
        }
      }
      final message = data['message'];
      if (message != null && message.toString().trim().isNotEmpty) {
        return message.toString();
      }
    }
    return fallback;
  }
}
