import 'package:flutter/material.dart';

import '../../teacher_attendance/data/models/teacher_attendance_models.dart';
import '../data/models/teacher_diary_model.dart';
import '../data/repositories/teacher_diary_repository.dart';

class TeacherDiaryFilter {
  final int? classId;
  final int? academicSessionId;
  final String? status;
  final DateTime? fromDate;
  final DateTime? toDate;

  const TeacherDiaryFilter({
    this.classId,
    this.academicSessionId,
    this.status,
    this.fromDate,
    this.toDate,
  });

  int get activeCount => [
    if (classId != null) 1,
    if (academicSessionId != null) 1,
    if ((status ?? '').isNotEmpty) 1,
    if (fromDate != null) 1,
    if (toDate != null) 1,
  ].length;

  bool get isActive => activeCount > 0;
}

class TeacherDiaryProvider extends ChangeNotifier {
  final TeacherDiaryRepository _repository;

  List<TeacherDiary> _diaries = [];
  List<TeacherClass> _classes = [];
  List<TeacherAcademicSession> _sessions = [];
  List<DiarySubject> _subjects = [];
  TeacherDiaryFilter _filter = const TeacherDiaryFilter();

  bool _isLoading = false;
  bool _isMoreLoading = false;
  String? _errorMessage;
  int _currentPage = 1;
  int _lastPage = 1;

  TeacherDiaryProvider({TeacherDiaryRepository? repository})
    : _repository = repository ?? TeacherDiaryRepository();

  List<TeacherDiary> get diaries => _diaries;
  List<TeacherClass> get classes => _classes;
  List<TeacherAcademicSession> get sessions => _sessions;
  List<DiarySubject> get subjects => _subjects;
  TeacherDiaryFilter get filter => _filter;

  bool get isLoading => _isLoading;
  bool get isMoreLoading => _isMoreLoading;
  String? get errorMessage => _errorMessage;
  bool get hasMore => _currentPage < _lastPage;
  bool get hasActiveFilters => _filter.isActive;

  Future<void> applyFilters(TeacherDiaryFilter filter) async {
    _filter = filter;
    await fetchDiaries(refresh: true);
  }

  Future<void> clearFilters() async {
    _filter = const TeacherDiaryFilter();
    await fetchDiaries(refresh: true);
  }

  Future<void> fetchDiaries({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    } else {
      if (_currentPage >= _lastPage || _isLoading || _isMoreLoading) return;
      _isMoreLoading = true;
      notifyListeners();
      _currentPage++;
    }

    try {
      final response = await _repository.fetchDiaries(
        page: _currentPage,
        classId: _filter.classId,
        academicSessionId: _filter.academicSessionId,
        status: _filter.status,
        fromDate: _formatDate(_filter.fromDate),
        toDate: _formatDate(_filter.toDate),
      );

      if (refresh) {
        _diaries = response.data;
      } else {
        _diaries.addAll(response.data);
      }

      _currentPage = response.currentPage;
      _lastPage = response.lastPage;
      _isLoading = false;
      _isMoreLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      _isMoreLoading = false;
      notifyListeners();
    }
  }

  Future<TeacherDiary?> getDiary(int id) async {
    try {
      return await _repository.getDiary(id);
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  Future<void> createDiary(Map<String, dynamic> diaryData) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.createDiary(diaryData);
      // Refresh list after creation
      await fetchDiaries(refresh: true);
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateDiary(int id, Map<String, dynamic> diaryData) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.updateDiary(id, diaryData);
      await fetchDiaries(refresh: true);
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteDiary(int id) async {
    // We might not want to show full screen loading for delete, but for safety let's do it or handle in UI
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.deleteDiary(id);
      // Remove from local list
      _diaries.removeWhere((d) => d.id == id);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> fetchMetadata() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Fetch classes and sessions together
      final results = await Future.wait([
        _repository.fetchClasses(),
        _repository.fetchAcademicSessions(),
      ]);

      _classes = results[0] as List<TeacherClass>;
      _sessions = results[1] as List<TeacherAcademicSession>;

      // Fetch subjects separately - if it fails, we still have classes and sessions
      try {
        _subjects = await _repository.fetchSubjects();
      } catch (e) {
        // Log error but don't block the form - subjects will just be empty
        _errorMessage =
            'Warning: ${e.toString().replaceAll('Exception: ', '')}';
        _subjects = [];
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  String? _formatDate(DateTime? date) {
    if (date == null) return null;
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  /// Reset provider state (call on logout)
  void reset() {
    _diaries = [];
    _classes = [];
    _sessions = [];
    _subjects = [];
    _filter = const TeacherDiaryFilter();
    _isLoading = false;
    _isMoreLoading = false;
    _errorMessage = null;
    _currentPage = 1;
    _lastPage = 1;
    notifyListeners();
  }
}
