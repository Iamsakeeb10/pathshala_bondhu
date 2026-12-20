import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../data/services/admin_parents_service.dart';
import '../models/admin_form_models.dart';
import '../models/admin_parent.dart';

class AdminParentFormProvider extends ChangeNotifier {
  final AdminParentsService _service;

  String? _parentId;
  AdminParent? _parent;
  AdminMutationResult? _lastResult;
  bool _isLoading = false;
  bool _isSaving = false;
  bool _isForbidden = false;
  bool _isInitialized = false;
  String? _errorMessage;
  String? _saveError;
  Map<String, List<String>> _fieldErrors = const {};
  bool _saveIgnored = false;
  int _generation = 0;

  AdminParentFormProvider({AdminParentsService? service})
    : _service = service ?? AdminParentsService();

  String? get parentId => _parentId;
  AdminParent? get parent => _parent;
  AdminMutationResult? get lastResult => _lastResult;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get isForbidden => _isForbidden;
  bool get isInitialized => _isInitialized;
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;
  String? get saveError => _saveError;
  Map<String, List<String>> get fieldErrors => _fieldErrors;
  bool get saveIgnored => _saveIgnored;

  Future<void> loadForCreate() async {
    _parentId = null;
    _parent = null;
    _lastResult = null;
    _errorMessage = null;
    _saveError = null;
    _isForbidden = false;
    _isLoading = true;
    _isInitialized = false;
    final generation = ++_generation;
    notifyListeners();
    try {
      await _service.getParentCreateOptions();
    } catch (_) {
      // Options are optional for this form. The fields remain available.
    }
    if (generation != _generation) return;
    _isLoading = false;
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> loadForEdit(String parentId) async {
    final normalized = parentId.trim();
    _parentId = normalized;
    _isLoading = true;
    _errorMessage = null;
    _saveError = null;
    _lastResult = null;
    _isForbidden = false;
    final generation = ++_generation;
    notifyListeners();

    try {
      AdminParent parent;
      try {
        parent = await _service.getParentForEdit(normalized);
      } on ApiException catch (error) {
        if (error.isForbidden) rethrow;
        parent = await _service.getParent(normalized);
      }
      if (generation != _generation) return;
      _parent = parent;
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
    } on ApiException catch (error) {
      if (generation != _generation) return;
      _parent = null;
      _isLoading = false;
      _isInitialized = true;
      _isForbidden = error.isForbidden;
      _errorMessage = error.message;
      notifyListeners();
    } catch (_) {
      if (generation != _generation) return;
      _parent = null;
      _isLoading = false;
      _isInitialized = true;
      _errorMessage = 'Something went wrong. Please try again.';
      notifyListeners();
    }
  }

  Future<AdminMutationResult?> save({
    required Map<String, dynamic> fields,
  }) async {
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
      final result = _parentId == null
          ? await _service.createParent(fields: fields)
          : await _service.updateParent(_parentId!, fields: fields);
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
}
