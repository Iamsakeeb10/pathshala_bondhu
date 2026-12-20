import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../data/services/admin_students_service.dart';
import '../models/admin_admission.dart';

class AdminAdmissionsProvider extends ChangeNotifier {
  final AdminStudentsService _service;

  final List<AdminAdmission> _admissions = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isInitialized = false;
  bool _isForbidden = false;
  String? _errorMessage;
  int _page = 1;
  int? _total;
  bool _hasMore = false;
  int _generation = 0;

  AdminAdmissionsProvider({AdminStudentsService? service})
    : _service = service ?? AdminStudentsService();

  List<AdminAdmission> get admissions => List.unmodifiable(_admissions);
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isInitialized => _isInitialized;
  bool get isForbidden => _isForbidden;
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;
  int? get total => _total;
  bool get hasMore => _hasMore;
  bool get isEmpty => _admissions.isEmpty;

  Future<void> initialize() {
    if (_isInitialized || _isLoading) return Future.value();
    return refresh();
  }

  Future<void> refresh() => _load(refresh: true);

  Future<void> retry() => _load(refresh: true);

  Future<void> loadMore() {
    if (_isLoading || _isLoadingMore || !_hasMore) return Future.value();
    return _load(loadMore: true);
  }

  Future<void> _load({bool refresh = false, bool loadMore = false}) async {
    if (_isLoading) return;
    final targetPage = loadMore ? _page + 1 : 1;
    _isLoading = !loadMore;
    _isLoadingMore = loadMore;
    _errorMessage = null;
    if (refresh) _isForbidden = false;
    final generation = ++_generation;
    notifyListeners();

    try {
      final page = await _service.getAdmissions(page: targetPage);
      if (generation != _generation) return;
      if (loadMore) {
        final existingIds = _admissions.map((item) => item.id).toSet();
        _admissions.addAll(
          page.items.where((item) => existingIds.add(item.id)),
        );
      } else {
        _admissions
          ..clear()
          ..addAll(page.items);
      }
      _page = page.page;
      _total = page.total ?? _admissions.length;
      _hasMore = page.hasMore;
      _isLoading = false;
      _isLoadingMore = false;
      _isInitialized = true;
      _isForbidden = false;
      _errorMessage = null;
      notifyListeners();
    } on ApiException catch (error) {
      if (generation != _generation) return;
      _handleFailure(error, clearData: !loadMore);
    } catch (_) {
      if (generation != _generation) return;
      _handleFailure(
        const ApiException(
          kind: ApiErrorKind.unknown,
          message: 'Something went wrong. Please try again.',
        ),
        clearData: !loadMore,
      );
    }
  }

  void _handleFailure(ApiException error, {required bool clearData}) {
    _isLoading = false;
    _isLoadingMore = false;
    _isInitialized = true;
    _errorMessage = error.message;
    _isForbidden = error.isForbidden;
    if (clearData) {
      _admissions.clear();
      _hasMore = false;
      _page = 1;
      _total = null;
    }
    notifyListeners();
  }
}
