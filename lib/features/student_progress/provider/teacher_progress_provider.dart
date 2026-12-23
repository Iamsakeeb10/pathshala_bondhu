import 'package:flutter/material.dart';

import '../../../core/network/api_exception.dart';
import '../data/progress_service.dart';
import '../models/progress_models.dart';
import '../utils/progress_format.dart';

class TeacherProgressDraft {
  final Map<String, num> scores;
  final String note;
  final bool cleared;

  const TeacherProgressDraft({
    this.scores = const {},
    this.note = '',
    this.cleared = false,
  });

  TeacherProgressDraft copyWith({
    Map<String, num>? scores,
    String? note,
    bool? cleared,
  }) {
    return TeacherProgressDraft(
      scores: scores ?? this.scores,
      note: note ?? this.note,
      cleared: cleared ?? this.cleared,
    );
  }
}

/// Teacher rating sheet for one class and date.
class TeacherProgressProvider extends ChangeNotifier {
  final ProgressService _service;

  TeacherProgressProvider({ProgressService? service})
    : _service = service ?? ProgressService();

  TeacherProgressSheet? _sheet;
  ProgressToppersResponse? _toppers;
  final Map<int, TeacherProgressDraft> _drafts = {};
  bool _isLoading = false;
  bool _isSaving = false;
  String? _error;
  String? _saveError;
  int? _classId;
  DateTime _date = progressToday();
  int _requestId = 0;

  TeacherProgressSheet? get sheet => _sheet;
  ProgressToppersResponse? get toppers => _toppers;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get error => _error;
  String? get saveError => _saveError;
  int? get classId => _classId;
  DateTime get date => _date;
  bool get hasUnsavedChanges => _drafts.isNotEmpty;

  TeacherProgressDraft draftFor(TeacherProgressRow row) {
    return _drafts[row.student.id] ??
        TeacherProgressDraft(scores: row.scores, note: row.note ?? '');
  }

  bool isRated(TeacherProgressRow row) {
    final draft = draftFor(row);
    if (draft.cleared) return false;
    return draft.scores.isNotEmpty;
  }

  num? scoreFor(TeacherProgressRow row) {
    final draft = draftFor(row);
    if (draft.cleared) return null;
    if (_drafts.containsKey(row.student.id)) {
      return previewProgressScore(draft.scores, _sheet?.criteria ?? const []);
    }
    return row.score;
  }

  Future<void> load({required int classId, DateTime? date}) async {
    final requestId = ++_requestId;
    _classId = classId;
    if (date != null) _date = date;
    _sheet = null;
    _toppers = null;
    _drafts.clear();
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final dateParam = progressDateParam(_date);
      final sheet = await _service.getTeacherSheet(
        classId: classId,
        date: dateParam,
      );
      if (requestId != _requestId) return;
      _sheet = sheet;
      try {
        final toppers = await _service.getToppers(
          period: 'day',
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
    _sheet = null;
    _toppers = null;
    _drafts.clear();
    _isLoading = false;
    _isSaving = false;
    _error = null;
    _saveError = null;
    _classId = null;
    _date = progressToday();
    notifyListeners();
  }

  void updateDraft(int studentId, TeacherProgressDraft draft) {
    _drafts[studentId] = draft;
    notifyListeners();
  }

  void clearDrafts() {
    _drafts.clear();
    notifyListeners();
  }

  Future<bool> save() async {
    final sheet = _sheet;
    if (sheet == null || _drafts.isEmpty) return true;
    _isSaving = true;
    _saveError = null;
    notifyListeners();

    try {
      final entries = <Map<String, dynamic>>[];
      for (final entry in _drafts.entries) {
        final draft = entry.value;
        entries.add({
          'student_id': entry.key,
          if (!draft.cleared && draft.scores.isNotEmpty) 'scores': draft.scores,
          if (!draft.cleared && draft.note.trim().isNotEmpty)
            'note': draft.note.trim(),
        });
      }
      await _service.saveTeacherRatings(
        date: progressDateParam(_date),
        entries: entries,
      );
      final classId = _classId;
      if (classId != null) {
        await load(classId: classId, date: _date);
      } else {
        _drafts.clear();
      }
      return true;
    } on ApiException catch (error) {
      _saveError = _firstSaveError(error);
      return false;
    } catch (error) {
      _saveError = error.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  String _firstSaveError(ApiException error) {
    final entries = error.firstFieldError('entries');
    if (entries != null) return entries;
    for (final messages in error.fieldErrors.values) {
      if (messages.isNotEmpty) return messages.first;
    }
    return error.message;
  }
}
