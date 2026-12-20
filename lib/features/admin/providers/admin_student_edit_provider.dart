import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../data/services/admin_students_service.dart';
import '../models/admin_form_models.dart';
import '../models/admin_student.dart';

class AdminStudentEditProvider extends ChangeNotifier {
  final AdminStudentsService _service;

  String? _studentId;
  AdminStudent? _student;
  AdminFormOptions _options = const AdminFormOptions();
  bool _isLoading = false;
  bool _isSaving = false;
  bool _isForbidden = false;
  bool _isInitialized = false;
  String? _errorMessage;
  String? _saveError;
  Map<String, List<String>> _fieldErrors = const {};
  bool _saveIgnored = false;
  int _generation = 0;

  AdminStudentEditProvider({AdminStudentsService? service})
    : _service = service ?? AdminStudentsService();

  AdminStudent? get student => _student;
  AdminFormOptions get options => _options;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get isForbidden => _isForbidden;
  bool get isInitialized => _isInitialized;
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;
  String? get saveError => _saveError;
  Map<String, List<String>> get fieldErrors => _fieldErrors;
  bool get saveIgnored => _saveIgnored;

  Future<void> load(String studentId, {bool force = false}) async {
    final normalized = studentId.trim();
    if (!force &&
        _isInitialized &&
        normalized == _studentId &&
        _student != null) {
      return;
    }
    _studentId = normalized;
    _isLoading = true;
    _errorMessage = null;
    _saveError = null;
    _isForbidden = false;
    final generation = ++_generation;
    notifyListeners();

    try {
      final student = await _service.getStudent(normalized);
      AdminFormOptions options;
      try {
        options = await _service.getStudentEditOptions(normalized);
      } on ApiException {
        options = AdminFormOptions(currentValues: student.raw);
      }
      if (generation != _generation) return;
      _student = student;
      _options = options;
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

  Future<AdminMutationResult?> save({
    required Map<String, dynamic> fields,
    MultipartFile? avatar,
  }) async {
    final id = _studentId;
    if (id == null) return null;
    if (_isSaving) {
      _saveIgnored = true;
      return null;
    }
    _saveIgnored = false;
    _fieldErrors = const {};
    _isSaving = true;
    _saveError = null;
    _errorMessage = null;
    notifyListeners();
    try {
      final result = await _service.updateStudent(
        id,
        fields: fields,
        avatar: avatar,
      );
      _isSaving = false;
      notifyListeners();
      return result;
    } on ApiException catch (error) {
      _isSaving = false;
      _saveError = error.message;
      _fieldErrors = error.fieldErrors;
      _errorMessage = error.message;
      _isForbidden = error.isForbidden;
      notifyListeners();
      return null;
    } catch (_) {
      _isSaving = false;
      _saveError = 'Something went wrong. Please try again.';
      _errorMessage = _saveError;
      notifyListeners();
      return null;
    }
  }

  void _handleFailure(ApiException error) {
    _isLoading = false;
    _isInitialized = true;
    _student = null;
    _options = const AdminFormOptions();
    _errorMessage = error.message;
    _isForbidden = error.isForbidden;
    notifyListeners();
  }
}
