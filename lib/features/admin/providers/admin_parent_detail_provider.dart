import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../data/services/admin_parents_service.dart';
import '../models/admin_parent.dart';

class AdminParentDetailProvider extends ChangeNotifier {
  final AdminParentsService _service;

  String? _parentId;
  AdminParent? _parent;
  bool _isLoading = false;
  bool _isForbidden = false;
  bool _isInitialized = false;
  String? _errorMessage;
  int _generation = 0;

  AdminParentDetailProvider({AdminParentsService? service})
    : _service = service ?? AdminParentsService();

  AdminParent? get parent => _parent;
  bool get isLoading => _isLoading;
  bool get isForbidden => _isForbidden;
  bool get isInitialized => _isInitialized;
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;

  Future<void> load(String parentId, {bool force = false}) async {
    final normalized = parentId.trim();
    if (!force &&
        _isInitialized &&
        normalized == _parentId &&
        _parent != null) {
      return;
    }
    if (_isLoading && normalized == _parentId) return;
    _parentId = normalized;
    _isLoading = true;
    _errorMessage = null;
    _isForbidden = false;
    final generation = ++_generation;
    notifyListeners();

    try {
      final parent = await _service.getParent(normalized);
      if (generation != _generation) return;
      _parent = parent;
      _isLoading = false;
      _isInitialized = true;
      _errorMessage = null;
      notifyListeners();
    } on ApiException catch (error) {
      if (generation != _generation) return;
      _isLoading = false;
      _isInitialized = true;
      _parent = null;
      _errorMessage = error.message;
      _isForbidden = error.isForbidden;
      notifyListeners();
    } catch (_) {
      if (generation != _generation) return;
      _isLoading = false;
      _isInitialized = true;
      _parent = null;
      _errorMessage = 'Something went wrong. Please try again.';
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    final id = _parentId;
    if (id == null) return;
    await load(id, force: true);
  }
}
