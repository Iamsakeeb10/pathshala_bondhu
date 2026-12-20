import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../data/services/admin_students_service.dart';
import '../models/admin_admission.dart';
import '../models/admin_form_models.dart';
import '../models/admin_student.dart';

class AdminAdmissionFormProvider extends ChangeNotifier {
  final AdminStudentsService _service;

  AdminFormOptions _options = const AdminFormOptions();
  AdminAdmission? _admission;
  String? _admissionId;
  List<AdminOption> _searchedStudents = const [];
  AdminMutationResult? _lastResult;
  bool _isLoading = false;
  bool _isLoadingStudents = false;
  bool _isSaving = false;
  bool _isForbidden = false;
  bool _isInitialized = false;
  String? _errorMessage;
  String? _saveError;
  Map<String, List<String>> _fieldErrors = const {};
  String? _studentSearchError;
  bool _studentsHaveMore = false;
  int _studentPage = 1;
  String _studentQuery = '';
  bool _loadingMoreStudents = false;
  int _generation = 0;
  int _studentGeneration = 0;

  AdminAdmissionFormProvider({AdminStudentsService? service})
    : _service = service ?? AdminStudentsService();

  AdminFormOptions get options => _options;
  AdminAdmission? get admission => _admission;
  String? get admissionId => _admissionId;
  AdminMutationResult? get lastResult => _lastResult;
  bool get isLoading => _isLoading;
  bool get isLoadingStudents => _isLoadingStudents;
  bool get isSaving => _isSaving;
  bool get isForbidden => _isForbidden;
  bool get isInitialized => _isInitialized;
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;
  String? get saveError => _saveError;
  Map<String, List<String>> get fieldErrors => _fieldErrors;
  String? get studentSearchError => _studentSearchError;
  bool get studentsHaveMore => _studentsHaveMore;
  bool get isLoadingMoreStudents => _loadingMoreStudents;

  List<AdminOption> get studentChoices {
    final result = <String, AdminOption>{};
    for (final option in [..._options.students, ..._searchedStudents]) {
      if (option.id.trim().isEmpty) continue;
      result.putIfAbsent(option.id, () => option);
    }
    return result.values.toList(growable: false);
  }

  Future<void> loadForCreate() async {
    _admission = null;
    _admissionId = null;
    await _load(create: true);
  }

  Future<void> loadForEdit(String admissionId) async {
    _admissionId = admissionId.trim();
    await _load(create: false);
  }

  Future<void> refresh() async {
    if (_admissionId == null) {
      await loadForCreate();
    } else {
      await loadForEdit(_admissionId!);
    }
  }

  Future<void> _load({required bool create}) async {
    _isLoading = true;
    _errorMessage = null;
    _saveError = null;
    _lastResult = null;
    _isForbidden = false;
    final generation = ++_generation;
    notifyListeners();

    try {
      if (create) {
        final admissionOptions = await _service.getAdmissionCreateOptions();
        AdminFormOptions enrollmentOptions = const AdminFormOptions();
        try {
          enrollmentOptions = await _service.getStudentCreateOptions();
        } on ApiException {
          enrollmentOptions = const AdminFormOptions();
        }
        if (generation != _generation) return;
        _options = admissionOptions.merge(enrollmentOptions);
        _admission = null;
      } else {
        final id = _admissionId!;
        final admission = await _service.getAdmission(id);
        AdminFormOptions options;
        try {
          options = await _service.getAdmissionEditOptions(id);
        } on ApiException {
          try {
            options = await _service.getAdmissionCreateOptions();
          } on ApiException {
            options = const AdminFormOptions();
          }
        }
        if (generation != _generation) return;
        _admission = admission;
        _options = options;
      }
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
    } on ApiException catch (error) {
      if (generation != _generation) return;
      _isLoading = false;
      _isInitialized = true;
      _isForbidden = error.isForbidden;
      _errorMessage = error.message;
      _options = const AdminFormOptions();
      _admission = null;
      notifyListeners();
    } catch (_) {
      if (generation != _generation) return;
      _isLoading = false;
      _isInitialized = true;
      _isForbidden = false;
      _errorMessage = 'Something went wrong. Please try again.';
      notifyListeners();
    }
  }

  Future<void> searchStudents(String query, {bool more = false}) async {
    if (more && (_loadingMoreStudents || !_studentsHaveMore)) return;
    final generation = ++_studentGeneration;
    if (!more) {
      _studentQuery = query.trim();
      _isLoadingStudents = true;
    } else {
      _loadingMoreStudents = true;
    }
    _studentSearchError = null;
    notifyListeners();
    try {
      final pageNumber = more ? _studentPage + 1 : 1;
      final page = await _service.getStudents(
        search: _studentQuery,
        status: 'current',
        page: pageNumber,
      );
      if (generation != _studentGeneration) return;
      final options = page.items.map(_studentToOption).toList();
      if (more) {
        final ids = _searchedStudents.map((item) => item.id).toSet();
        _searchedStudents = [
          ..._searchedStudents,
          ...options.where((item) => ids.add(item.id)),
        ];
      } else {
        _searchedStudents = options;
      }
      _studentPage = page.page;
      _studentsHaveMore = page.hasMore;
      _isLoadingStudents = false;
      _loadingMoreStudents = false;
      notifyListeners();
    } on ApiException catch (error) {
      if (generation != _studentGeneration) return;
      _isLoadingStudents = false;
      _loadingMoreStudents = false;
      _studentSearchError = error.message;
      if (!more) _searchedStudents = const [];
      notifyListeners();
    } catch (_) {
      if (generation != _studentGeneration) return;
      _isLoadingStudents = false;
      _loadingMoreStudents = false;
      _studentSearchError = 'Something went wrong. Please try again.';
      if (!more) _searchedStudents = const [];
      notifyListeners();
    }
  }

  Future<void> loadMoreStudents() => searchStudents(_studentQuery, more: true);

  Future<AdminMutationResult?> submit({
    required bool newStudent,
    required Map<String, dynamic> enrollmentFields,
    String? existingStudentId,
    required String admissionDate,
    String? notes,
    required List<Map<String, dynamic>> feeItems,
    MultipartFile? avatar,
  }) async {
    if (_isSaving) return null;
    if (!newStudent && feeItems.isEmpty) {
      _saveError =
          'Choose at least one fee line to record an admission for an existing student.';
      notifyListeners();
      return null;
    }
    if (feeItems.isNotEmpty &&
        (admissionDate.trim().isEmpty || feeItems.any(_invalidFeeItem))) {
      _saveError = 'Please check the admission date and fee lines.';
      notifyListeners();
      return null;
    }

    _isSaving = true;
    _saveError = null;
    _fieldErrors = const {};
    _errorMessage = null;
    notifyListeners();
    try {
      final AdminMutationResult result;
      if (feeItems.isEmpty) {
        result = await _service.createStudent(
          fields: enrollmentFields,
          avatar: avatar,
        );
      } else {
        final fields = <String, dynamic>{
          'student_mode': newStudent ? 'new' : 'existing',
        };
        if (newStudent) {
          fields.addAll(enrollmentFields);
        } else {
          fields['student_id'] = existingStudentId?.trim() ?? '';
        }
        fields['admission_date'] = admissionDate.trim();
        if (notes != null && notes.trim().isNotEmpty) {
          fields['notes'] = notes.trim();
        }
        result = await _service.createAdmission(
          fields: fields,
          feeItems: feeItems,
          avatar: avatar,
        );
      }
      _lastResult = result;
      _isSaving = false;
      notifyListeners();
      return result;
    } on ApiException catch (error) {
      _isSaving = false;
      _saveError = error.message;
      _fieldErrors = error.fieldErrors;
      _isForbidden = error.isForbidden;
      notifyListeners();
      return null;
    } catch (_) {
      _isSaving = false;
      _saveError = 'Something went wrong. Please try again.';
      notifyListeners();
      return null;
    }
  }

  Future<AdminMutationResult?> submitEdit({
    required String studentId,
    required String admissionDate,
    String? notes,
    required List<Map<String, dynamic>> feeItems,
  }) async {
    final id = _admissionId;
    if (id == null || _isSaving) return null;
    if (studentId.trim().isEmpty ||
        admissionDate.trim().isEmpty ||
        feeItems.isEmpty ||
        feeItems.any(_invalidFeeItem)) {
      _saveError = 'Please check the student, admission date, and fee lines.';
      notifyListeners();
      return null;
    }

    _isSaving = true;
    _saveError = null;
    _fieldErrors = const {};
    notifyListeners();
    try {
      final result = await _service.updateAdmission(
        id,
        fields: {
          'student_id': studentId.trim(),
          'admission_date': admissionDate.trim(),
          'notes': notes?.trim() ?? '',
        },
        feeItems: feeItems,
      );
      _lastResult = result;
      _isSaving = false;
      notifyListeners();
      return result;
    } on ApiException catch (error) {
      _isSaving = false;
      _saveError = error.message;
      _fieldErrors = error.fieldErrors;
      _isForbidden = error.isForbidden;
      notifyListeners();
      return null;
    } catch (_) {
      _isSaving = false;
      _saveError = 'Something went wrong. Please try again.';
      notifyListeners();
      return null;
    }
  }

  static bool _invalidFeeItem(Map<String, dynamic> item) {
    final type = item['fee_type_id']?.toString().trim() ?? '';
    final amount = item['amount'];
    final number = amount is num
        ? amount
        : num.tryParse(amount?.toString().trim() ?? '');
    return type.isEmpty || number == null || number < 0;
  }

  static AdminOption _studentToOption(AdminStudent student) {
    final parts = [
      if (student.displayId.trim().isNotEmpty) student.displayId.trim(),
      if ((student.className ?? '').trim().isNotEmpty)
        student.className!.trim(),
      if ((student.rollNo ?? '').trim().isNotEmpty)
        'Roll ${student.rollNo!.trim()}',
      if ((student.parentPhone ?? '').trim().isNotEmpty)
        student.parentPhone!.trim(),
    ];
    return AdminOption(
      id: student.id,
      label: student.name.trim().isEmpty ? student.id : student.name.trim(),
      subtitle: parts.isEmpty ? null : parts.join(' · '),
      raw: student.raw,
    );
  }
}
