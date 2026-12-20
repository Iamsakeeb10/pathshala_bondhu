import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../data/services/admin_students_service.dart';
import '../models/admin_student.dart';

class AdminStudentDetailProvider extends ChangeNotifier {
  final AdminStudentsService _service;

  String? _studentId;
  AdminStudent? _student;
  bool _isLoading = false;
  bool _isForbidden = false;
  bool _isInitialized = false;
  String? _errorMessage;
  int _generation = 0;

  AdminStudentDetailProvider({AdminStudentsService? service})
    : _service = service ?? AdminStudentsService();

  AdminStudent? get student => _student;
  bool get isLoading => _isLoading;
  bool get isForbidden => _isForbidden;
  bool get isInitialized => _isInitialized;
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;

  Future<void> load(String studentId, {bool force = false}) async {
    final normalized = studentId.trim();
    if (normalized.isEmpty) {
      _errorMessage = 'Student ID is missing.';
      _isInitialized = true;
      _student = null;
      notifyListeners();
      return;
    }
    if (!force &&
        _isInitialized &&
        normalized == _studentId &&
        _student != null) {
      return;
    }
    if (_isLoading && normalized == _studentId) return;

    _studentId = normalized;
    _isLoading = true;
    _errorMessage = null;
    _isForbidden = false;
    final generation = ++_generation;
    notifyListeners();

    try {
      final student = await _service.getStudent(normalized);
      if (generation != _generation) return;
      _student = student;
      _isLoading = false;
      _isInitialized = true;
      _errorMessage = null;
      notifyListeners();
    } on ApiException catch (error) {
      if (generation != _generation) return;
      _handleFailure(error);
    } catch (_) {
      if (generation != _generation) return;
      _handleFailure(
        const ApiException(
          kind: ApiErrorKind.unknown,
          message: 'Something went wrong. Please try again.',
        ),
      );
    }
  }

  Future<void> refresh() async {
    final id = _studentId;
    if (id == null) return;
    await load(id, force: true);
  }

  void _handleFailure(ApiException error) {
    _isLoading = false;
    _isInitialized = true;
    _student = null;
    _errorMessage = error.message;
    _isForbidden = error.isForbidden;
    notifyListeners();
  }
}
