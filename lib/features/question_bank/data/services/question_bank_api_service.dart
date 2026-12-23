/// Question Bank API Service
/// Handles all API calls for Question Bank feature

import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/token_storage.dart';
import '../models/question_model.dart';
import 'question_bank_auth_service.dart';

/// API endpoints for Question Bank
class QBApiEndpoints {
  static const String auth = '/teacher/login';
  static const String questions = '/questions';
  static const String classes = '/classes';
  static const String subjects = '/subjects';
}

/// Question Bank API Service
class QuestionBankApiService {
  final DioClient _dioClient;
  final QuestionBankAuthService _authService;

  QuestionBankApiService({
    DioClient? dioClient,
    QuestionBankAuthService? authService,
  }) : _dioClient = dioClient ?? DioClient(),
       _authService = authService ?? QuestionBankAuthService.instance;

  /// Authenticate teacher for Question Bank access
  /// Returns token on success, throws on failure
  Future<String> authenticate(String email, String password) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.teacherLogin,
        data: {'email': email, 'password': password},
      );

      final body = response.data is Map
          ? Map<String, dynamic>.from(response.data as Map)
          : <String, dynamic>{};
      final nested = body['data'] is Map
          ? Map<String, dynamic>.from(body['data'] as Map)
          : const <String, dynamic>{};
      final token = (body['token'] ?? nested['token'])?.toString().trim() ?? '';

      if (response.statusCode == 200 &&
          (body['success'] != false) &&
          token.isNotEmpty) {
        await _authService.saveToken(token, email: email);
        await TokenStorage.saveToken(token);
        return token;
      }

      throw Exception((body['message'] ?? 'Authentication failed').toString());
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw Exception('Invalid email or password');
      }
      final data = e.response?.data;
      final message = data is Map ? data['message']?.toString() : null;
      throw Exception(message ?? 'Authentication failed. Please try again.');
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  /// Validate session and refresh if needed
  /// Returns true if session is valid, false if re-authentication needed
  Future<bool> validateSession() async {
    return await _authService.isSessionValid();
  }

  /// Fetch questions with pagination
  Future<PaginatedQuestionResponse> fetchQuestions({
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final response = await _dioClient.get(
        QBApiEndpoints.questions,
        queryParameters: {'page': page, 'per_page': perPage},
      );

      if (response.statusCode == 200) {
        // Refresh session on successful API call
        return PaginatedQuestionResponse.fromJson(response.data);
      }

      throw Exception('Failed to load questions');
    } on DioException catch (e) {
      _handleDioError(e);
      rethrow;
    }
  }

  /// Get single question by ID
  Future<Question> getQuestion(int id) async {
    try {
      final response = await _dioClient.get('${QBApiEndpoints.questions}/$id');

      if (response.statusCode == 200) {
        final json =
            response.data['question'] ?? response.data['data'] ?? response.data;
        return Question.fromJson(json);
      }

      throw Exception('Failed to load question');
    } on DioException catch (e) {
      _handleDioError(e);
      rethrow;
    }
  }

  /// Create new question
  Future<Question> createQuestion(Question question) async {
    try {
      final response = await _dioClient.post(
        QBApiEndpoints.questions,
        data: question.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final json =
            response.data['question'] ?? response.data['data'] ?? response.data;
        return Question.fromJson(json);
      }

      throw Exception(
        _responseMessage(response.data, 'Failed to create question'),
      );
    } on DioException catch (e) {
      _handleDioError(e);
      rethrow;
    }
  }

  /// Update existing question
  Future<Question> updateQuestion(int id, Question question) async {
    try {
      final response = await _dioClient.put(
        '${QBApiEndpoints.questions}/$id',
        data: question.toJson(),
      );

      if (response.statusCode == 200) {
        final json =
            response.data['question'] ?? response.data['data'] ?? response.data;
        return Question.fromJson(json);
      }

      throw Exception(
        _responseMessage(response.data, 'Failed to update question'),
      );
    } on DioException catch (e) {
      _handleDioError(e);
      rethrow;
    }
  }

  /// Delete question
  Future<void> deleteQuestion(int id) async {
    try {
      final response = await _dioClient.delete(
        '${QBApiEndpoints.questions}/$id',
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception(
          _responseMessage(response.data, 'Failed to delete question'),
        );
      }
    } on DioException catch (e) {
      _handleDioError(e);
      rethrow;
    }
  }

  /// Fetch available classes
  Future<List<QuestionClass>> fetchClasses() async {
    try {
      final response = await _dioClient.get(QBApiEndpoints.classes);

      if (response.statusCode == 200) {
        final List<dynamic> classesJson =
            response.data['classes'] ?? response.data['data'] ?? [];
        return classesJson
            .map((json) => QuestionClass.fromJson(json as Map<String, dynamic>))
            .toList();
      }

      return [];
    } on DioException catch (e) {
      _handleDioError(e);
      return [];
    }
  }

  /// Fetch available subjects
  Future<List<QuestionSubject>> fetchSubjects() async {
    try {
      final response = await _dioClient.get(QBApiEndpoints.subjects);

      if (response.statusCode == 200) {
        final List<dynamic> subjectsJson =
            response.data['subjects'] ?? response.data['data'] ?? [];
        return subjectsJson
            .map(
              (json) => QuestionSubject.fromJson(json as Map<String, dynamic>),
            )
            .toList();
      }

      return [];
    } on DioException catch (e) {
      print('Error fetching subjects: $e');
      return [];
    }
  }

  /// Handle Dio errors
  void _handleDioError(DioException e) {
    if (e.response?.statusCode == 401) {
      throw SessionExpiredException('Session expired, please login again');
    }

    if (e.response?.statusCode == 404) {
      throw NotFoundException('Question not found');
    }

    if (e.response?.statusCode == 403) {
      throw ForbiddenException(
        'You don\'t have permission to perform this action',
      );
    }

    final data = e.response?.data;
    final message = data is Map ? data['message']?.toString() : null;
    throw Exception(message ?? 'An error occurred. Please try again.');
  }

  /// Logout from Question Bank
  Future<void> logout() async {
    await _authService.clearSession();
  }
}

String _responseMessage(dynamic data, String fallback) {
  if (data is Map && data['message'] != null) {
    return data['message'].toString();
  }
  return fallback;
}

/// Custom exceptions for Question Bank
class SessionExpiredException implements Exception {
  final String message;
  SessionExpiredException(this.message);
  @override
  String toString() => message;
}

class NotFoundException implements Exception {
  final String message;
  NotFoundException(this.message);
  @override
  String toString() => message;
}

class ForbiddenException implements Exception {
  final String message;
  ForbiddenException(this.message);
  @override
  String toString() => message;
}
