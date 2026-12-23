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
  List<DiaryClassOption> _classOptions = [];
  List<TeacherAcademicSession> _sessions = [];
  List<DiarySubject> _subjects = [];
  TeacherAcademicSession? _currentSession;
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
  List<DiaryClassOption> get classOptions => _classOptions;
  List<TeacherAcademicSession> get sessions => _sessions;
  List<DiarySubject> get subjects => _subjects;
  TeacherAcademicSession? get currentSession => _currentSession;
  TeacherDiaryFilter get filter => _filter;

  List<DiarySubject> subjectsForClass(int? classId) {
    if (classId == null) return _subjects;
    for (final option in _classOptions) {
      if (option.id == classId) return option.subjects;
    }
    return _subjects;
  }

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
      final results = await Future.wait([
        _tryFetchDiaryOptions(),
        _tryFetchSessions(),
      ]);
      final options = results[0] as DiaryOptions?;
      final sessions = results[1] as List<TeacherAcademicSession>?;

      if (options != null && options.classes.isNotEmpty) {
        _classOptions = options.classes;
        _classes = options.classes.map((c) => c.toTeacherClass()).toList();
        final uniqueSubjects = <int, DiarySubject>{};
        for (final option in options.classes) {
          for (final subject in option.subjects) {
            uniqueSubjects.putIfAbsent(subject.id, () => subject);
          }
        }
        _subjects = uniqueSubjects.values.toList();
        _currentSession = options.currentSession;
      } else {
        _classOptions = [];
        _classes = await _repository.fetchClasses();
        _subjects = await _repository.fetchSubjects();
        _currentSession = null;
      }

      if (sessions != null && sessions.isNotEmpty) {
        _sessions = sessions;
      } else if (_currentSession != null) {
        _sessions = [_currentSession!];
      } else {
        _sessions = [];
        try {
          _sessions = await _repository.fetchAcademicSessions();
        } catch (_) {}
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<DiaryOptions?> _tryFetchDiaryOptions() async {
    try {
      return await _repository.fetchDiaryOptions();
    } catch (_) {
      return null;
    }
  }

  Future<List<TeacherAcademicSession>?> _tryFetchSessions() async {
    try {
      return await _repository.fetchAcademicSessions();
    } catch (_) {
      return null;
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
    _classOptions = [];
    _sessions = [];
    _subjects = [];
    _currentSession = null;
    _filter = const TeacherDiaryFilter();
    _isLoading = false;
    _isMoreLoading = false;
    _errorMessage = null;
    _currentPage = 1;
    _lastPage = 1;
    notifyListeners();
  }
}
