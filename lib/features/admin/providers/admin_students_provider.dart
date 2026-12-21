import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../data/services/admin_students_service.dart';
import '../models/admin_form_models.dart';
import '../models/admin_student.dart';

class AdminStudentsProvider extends ChangeNotifier {
  final AdminStudentsService _service;

  final List<AdminStudent> _students = [];
  final Map<String, String> _classLabels = {};
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isInitialized = false;
  bool _isForbidden = false;
  String? _errorMessage;
  String _query = '';
  String? _classId;
  String _status = 'current';
  int _page = 1;
  int? _total;
  bool _hasMore = false;
  int _generation = 0;
  bool _reloadPending = false;
  bool _classesRequested = false;
  final List<AdminOption> _allClasses = [];

  AdminStudentsProvider({AdminStudentsService? service})
    : _service = service ?? AdminStudentsService();

  List<AdminStudent> get students => List.unmodifiable(_students);
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isInitialized => _isInitialized;
  bool get isForbidden => _isForbidden;
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;
  String get query => _query;
  String? get classId => _classId;
  String get status => _status;
  int? get total => _total;
  bool get hasMore => _hasMore;
  bool get isEmpty => _students.isEmpty;

  List<AdminOption> get classOptions {
    final labels = <String, String>{};
    final seenLabels = <String>{};
    void add(String id, String label) {
      final normalizedId = id.trim();
      if (normalizedId.isEmpty) return;
      final normalizedLabel = label.trim().isEmpty
          ? normalizedId
          : label.trim();
      if (!seenLabels.add(normalizedLabel.toLowerCase())) return;
      labels[normalizedId] = normalizedLabel;
    }

    for (final option in _allClasses) {
      add(option.id, option.label);
    }
    for (final entry in _classLabels.entries) {
      add(entry.key, entry.value);
    }
    final entries = labels.entries.toList()
      ..sort((a, b) => a.value.toLowerCase().compareTo(b.value.toLowerCase()));
    return entries
        .map((entry) => AdminOption(id: entry.key, label: entry.value))
        .toList(growable: false);
  }

  Future<void> initialize() {
    if (_isInitialized || _isLoading) return Future.value();
    loadClassOptions();
    return refresh();
  }

  Future<void> loadClassOptions() async {
    if (_classesRequested) return;
    _classesRequested = true;
    try {
      final classes = await _service.getClasses();
      _allClasses
        ..clear()
        ..addAll(classes);
      notifyListeners();
    } catch (_) {
      // The filter keeps classes found on loaded students when the class list is unavailable.
    }
  }

  Future<void> refresh() => _load(refresh: true);

  Future<void> retry() => _load(refresh: true);

  Future<void> loadMore() {
    if (_isLoading || _isLoadingMore || !_hasMore) return Future.value();
    return _load(loadMore: true);
  }

  Future<void> updateQuery(String value) {
    final normalized = value.trim();
    if (normalized == _query) return Future.value();
    _query = normalized;
    return _load(refresh: true);
  }

  Future<void> updateClassFilter(String? value) {
    final normalized = value?.trim() ?? '';
    final next = normalized.isEmpty ? null : normalized;
    if (next == _classId) return Future.value();
    _classId = next;
    return _load(refresh: true);
  }

  Future<void> updateStatus(String value) {
    final normalized = value.trim().isEmpty ? 'current' : value.trim();
    if (normalized == _status) return Future.value();
    _status = normalized;
    return _load(refresh: true);
  }

  Future<void> updateFilters({required String status, String? classId}) {
    final normalizedStatus = status.trim().isEmpty ? 'current' : status.trim();
    final normalizedClass = classId?.trim() ?? '';
    final nextClass = normalizedClass.isEmpty ? null : normalizedClass;
    if (normalizedStatus == _status && nextClass == _classId) {
      return Future.value();
    }
    _status = normalizedStatus;
    _classId = nextClass;
    return _load(refresh: true);
  }

  Future<void> clearFilters() {
    if (_query.isEmpty && _classId == null && _status == 'current') {
      return Future.value();
    }
    _query = '';
    _classId = null;
    _status = 'current';
    return _load(refresh: true);
  }

  Future<void> _load({bool refresh = false, bool loadMore = false}) async {
    if (_isLoading || _isLoadingMore) {
      if (!loadMore) {
        _reloadPending = true;
        _generation++;
      }
      return;
    }

    final targetPage = loadMore ? _page + 1 : 1;
    _isLoading = !loadMore;
    _isLoadingMore = loadMore;
    _errorMessage = null;
    if (refresh) _isForbidden = false;
    final generation = ++_generation;
    notifyListeners();

    try {
      final page = await _service.getStudents(
        search: _query,
        classId: _classId,
        status: _status,
        page: targetPage,
      );
      if (generation != _generation) {
        await _reloadIfPending();
        return;
      }

      if (loadMore) {
        final existingIds = _students.map((student) => student.id).toSet();
        _students.addAll(
          page.items.where((student) => existingIds.add(student.id)),
        );
      } else {
        _students
          ..clear()
          ..addAll(page.items);
      }
      _rememberClasses(page.items);
      _page = page.page;
      _total = page.total ?? _students.length;
      _hasMore = page.hasMore;
      _isLoading = false;
      _isLoadingMore = false;
      _isInitialized = true;
      _isForbidden = false;
      _errorMessage = null;
      notifyListeners();
      await _reloadIfPending();
    } on ApiException catch (error) {
      if (generation != _generation) {
        await _reloadIfPending();
        return;
      }
      _handleFailure(error, clearData: !loadMore);
      await _reloadIfPending();
    } catch (_) {
      if (generation != _generation) {
        await _reloadIfPending();
        return;
      }
      _handleFailure(
        const ApiException(
          kind: ApiErrorKind.unknown,
          message: 'Something went wrong. Please try again.',
        ),
        clearData: !loadMore,
      );
      await _reloadIfPending();
    }
  }

  Future<void> _reloadIfPending() async {
    if (!_reloadPending) return;
    _reloadPending = false;
    _isLoading = false;
    _isLoadingMore = false;
    await _load(refresh: true);
  }

  void _rememberClasses(List<AdminStudent> items) {
    for (final student in items) {
      final id = student.classId?.trim() ?? '';
      final label = student.className?.trim() ?? '';
      if (id.isNotEmpty && label.isNotEmpty) {
        _classLabels[id] = label;
      }
    }
  }

  void _handleFailure(ApiException error, {required bool clearData}) {
    _isLoading = false;
    _isLoadingMore = false;
    _isInitialized = true;
    _errorMessage = error.message;
    _isForbidden = error.isForbidden;
    if (clearData) {
      _students.clear();
      _hasMore = false;
      _page = 1;
      _total = null;
    }
    notifyListeners();
  }
}
