import 'package:flutter/material.dart';

import '../../../core/network/api_exception.dart';
import '../../auth/data/models/parent_models.dart';
import '../../../shared/utils/selected_child.dart';
import '../data/progress_service.dart';
import '../models/progress_models.dart';
import '../utils/progress_format.dart';

/// Parent view of a child's daily, weekly, or monthly progress.
///
/// Home always keeps today's rating. Details filters stay on their own
/// period, date, and response so going back does not change the home card.
class ParentProgressProvider extends ChangeNotifier {
  final ProgressService _service;

  ParentProgressProvider({ProgressService? service})
    : _service = service ?? ProgressService();

  ParentProgressResponse? _homeResponse;
  ParentProgressResponse? _response;
  ProgressToppersResponse? _toppers;
  bool _homeLoading = false;
  bool _isLoading = false;
  String? _homeError;
  String? _error;
  String _period = 'day';
  DateTime _date = progressToday();
  int? _homeStudentId;
  int? _studentId;
  int _requestId = 0;
  int _homeRequestId = 0;

  ParentProgressResponse? get response => _response;
  ProgressToppersResponse? get toppers => _toppers;
  bool get homeLoading => _homeLoading;
  bool get isLoading => _isLoading;
  String? get homeError => _homeError;
  String? get error => _error;
  String get period => _period;
  DateTime get date => _date;
  bool get hasHomeData => _homeResponse != null;
  bool get hasData => _response != null;

  ParentProgressChild? homeChildFor(StudentInfo? selected) {
    return _childFrom(_homeResponse, selected);
  }

  ParentProgressChild? childFor(StudentInfo? selected) {
    return _childFrom(_response, selected);
  }

  ParentProgressChild? _childFrom(
    ParentProgressResponse? response,
    StudentInfo? selected,
  ) {
    final children = response?.children ?? const <ParentProgressChild>[];
    if (children.isEmpty) return null;
    if (selected == null) return children.first;
    final matches = recordsForSelectedChild(
      records: children,
      selected: selected,
      studentIdOf: (child) => child.student.id.toString(),
    );
    if (matches.isNotEmpty) return matches.first;
    return null;
  }

  /// Loads today's rating for the parent home card.
  Future<void> fetchHome({StudentInfo? student}) async {
    final requestId = ++_homeRequestId;
    _homeStudentId = student?.id;
    _homeResponse = null;
    _homeLoading = true;
    _homeError = null;
    notifyListeners();

    try {
      final response = await _service.getParentProgress(
        period: 'day',
        date: progressDateParam(progressToday()),
        studentId: _homeStudentId,
      );
      if (requestId != _homeRequestId) return;
      _homeResponse = response;
      _homeError = null;
    } on ApiException catch (error) {
      if (requestId != _homeRequestId) return;
      _homeError = error.message;
    } catch (error) {
      if (requestId != _homeRequestId) return;
      _homeError = error.toString().replaceAll('Exception: ', '');
    } finally {
      if (requestId == _homeRequestId) {
        _homeLoading = false;
        notifyListeners();
      }
    }
  }

  /// Loads the details screen for the selected period and date.
  Future<void> fetch({
    StudentInfo? student,
    String? period,
    DateTime? date,
    bool includeToppers = true,
  }) async {
    final requestId = ++_requestId;
    if (period != null) _period = period;
    if (date != null) _date = date;
    _studentId = student?.id;
    _response = null;
    _toppers = null;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final dateParam = progressDateParam(_date);
      final response = await _service.getParentProgress(
        period: _period,
        date: dateParam,
        studentId: _studentId,
      );
      if (requestId != _requestId) return;
      _response = response;
      if (includeToppers) {
        final classId = int.tryParse(student?.classId ?? '');
        try {
          final toppers = await _service.getToppers(
            period: _period,
            date: dateParam,
            classId: classId,
          );
          if (requestId != _requestId) return;
          _toppers = toppers;
        } catch (_) {
          if (requestId != _requestId) return;
          _toppers = const ProgressToppersResponse(
            period: 'day',
            from: '',
            to: '',
            toppers: [],
          );
        }
      }
      _error = null;
    } on ApiException catch (error) {
      if (requestId != _requestId) return;
      _error = error.message;
    } catch (error) {
      if (requestId != _requestId) return;
      _error = error.toString().replaceAll('Exception: ', '');
    } finally {
      if (requestId == _requestId) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  void clear() {
    _requestId++;
    _homeRequestId++;
    _homeResponse = null;
    _response = null;
    _toppers = null;
    _homeError = null;
    _error = null;
    _homeLoading = false;
    _isLoading = false;
    _homeStudentId = null;
    _studentId = null;
    notifyListeners();
  }
}
