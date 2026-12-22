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
      final loaded = _status == 'left'
          ? await _loadLeftStudents(generation)
          : await _loadCurrentStudents(targetPage, generation);
      if (generation != _generation || loaded == null) {
        await _reloadIfPending();
        return;
      }

      if (loadMore && _status != 'left') {
        final existingIds = _students.map((student) => student.id).toSet();
        _students.addAll(
          loaded.items.where((student) => existingIds.add(student.id)),
        );
      } else {
        _students
          ..clear()
          ..addAll(loaded.items);
      }
      _rememberClasses(loaded.seen);
      _page = loaded.page;
      _total = loaded.allPagesLoaded ? _students.length : loaded.total;
      _hasMore = loaded.hasMore;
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

  /// Loads Current pages and leaves out students whose record has a leaving date.
  ///
  /// Pages that contain only students who have left are skipped so the list
  /// continues to the next page that has current students.
  Future<_LoadedStudents?> _loadCurrentStudents(
    int startPage,
    int generation,
  ) async {
    final visible = <AdminStudent>[];
    final seen = <AdminStudent>[];
    var pageNumber = startPage;
    AdminStudentPage? page;
    final visited = <int>{};

    while (visited.add(pageNumber)) {
      page = await _service.getStudents(
        search: _query,
        classId: _classId,
        status: 'current',
        page: pageNumber,
      );
      if (generation != _generation) return null;
      seen.addAll(page.items);
      visible.addAll(page.items.where((student) => !student.isLeft));
      if (visible.isNotEmpty || !page.hasMore) break;
      pageNumber = page.page + 1;
    }

    final result = page;
    return _LoadedStudents(
      items: visible,
      seen: seen,
      page: result?.page ?? startPage,
      total: result?.total,
      hasMore: result?.hasMore ?? false,
      allPagesLoaded: !(result?.hasMore ?? false) && startPage == 1,
    );
  }

  /// Loads students returned by the Left filter and students with a leaving
  /// date that the Current response still includes.
  Future<_LoadedStudents?> _loadLeftStudents(int generation) async {
    final left = await _loadAllPages('left', generation);
    if (left == null) return null;
    final current = await _loadAllPages('current', generation);
    if (current == null) return null;

    final items = <AdminStudent>[];
    final ids = <String>{};
    for (final student in left.items) {
      if (ids.add(_studentKey(student))) items.add(student);
    }
    for (final student in current.items) {
      if (!student.isLeft) continue;
      if (ids.add(_studentKey(student))) items.add(student);
    }

    return _LoadedStudents(
      items: items,
      seen: [...left.items, ...current.items],
      page: 1,
      total: items.length,
      hasMore: false,
      allPagesLoaded: true,
    );
  }

  Future<_LoadedStudents?> _loadAllPages(String status, int generation) async {
    final items = <AdminStudent>[];
    final visited = <int>{};
    var pageNumber = 1;
    while (visited.add(pageNumber) && pageNumber <= 100) {
      final page = await _service.getStudents(
        search: _query,
        classId: _classId,
        status: status,
        page: pageNumber,
      );
      if (generation != _generation) return null;
      items.addAll(page.items);
      if (!page.hasMore || page.items.isEmpty) break;
      final next = page.page + 1;
      if (next <= pageNumber) break;
      pageNumber = next;
    }
    return _LoadedStudents(
      items: items,
      seen: items,
      page: pageNumber,
      total: items.length,
      hasMore: false,
      allPagesLoaded: true,
    );
  }

  static String _studentKey(AdminStudent student) {
    final id = student.id.trim();
    if (id.isNotEmpty) return id;
    return '${student.name}|${student.rollNo ?? ''}|${student.publicId ?? ''}';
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

class _LoadedStudents {
  final List<AdminStudent> items;
  final List<AdminStudent> seen;
  final int page;
  final int? total;
  final bool hasMore;
  final bool allPagesLoaded;

  const _LoadedStudents({
    required this.items,
    required this.seen,
    required this.page,
    required this.total,
    required this.hasMore,
    required this.allPagesLoaded,
  });
}
