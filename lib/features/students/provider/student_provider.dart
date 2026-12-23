import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../auth/data/models/parent_models.dart';
import '../../auth/data/services/auth_service.dart';

/// Provider for managing student selection (Parent flow only).
class StudentProvider extends ChangeNotifier {
  static const String _selectedStudentKey = 'selected_student_id';

  final AuthService _authService;

  List<StudentInfo> _students = [];
  StudentInfo? _selectedStudent;
  bool _isLoading = false;
  String? _errorMessage;

  StudentProvider({AuthService? authService})
    : _authService = authService ?? AuthService();

  List<StudentInfo> get students => _students;
  StudentInfo? get selectedStudent => _selectedStudent;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasMultipleStudents => _students.length > 1;
  bool get hasSingleStudent => _students.length == 1;
  bool get hasNoStudents => _students.isEmpty;

  /// Fetch students list from API and restore the last selected child.
  Future<void> fetchStudents() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _authService.getParentStudents();
      _students = response.students;
      await _restoreSelection();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _restoreSelection() async {
    if (_students.isEmpty) {
      _selectedStudent = null;
      return;
    }

    final current = _selectedStudent;
    if (current != null) {
      for (final student in _students) {
        if (student.studentId == current.studentId ||
            student.id == current.id) {
          _selectedStudent = student;
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_selectedStudentKey, student.studentId);
          return;
        }
      }
    }

    final prefs = await SharedPreferences.getInstance();
    final savedId = prefs.getString(_selectedStudentKey);
    StudentInfo? match;
    if (savedId != null) {
      for (final student in _students) {
        if (student.studentId == savedId || student.id.toString() == savedId) {
          match = student;
          break;
        }
      }
    }

    _selectedStudent = match ?? _students.first;
    await prefs.setString(_selectedStudentKey, _selectedStudent!.studentId);
  }

  /// Select a student and persist the choice.
  Future<void> selectStudent(StudentInfo student) async {
    if (_selectedStudent?.studentId == student.studentId &&
        _selectedStudent?.id == student.id) {
      return;
    }
    _selectedStudent = student;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_selectedStudentKey, student.studentId);
  }

  void clearSelection() {
    _selectedStudent = null;
    notifyListeners();
  }

  /// Clear all data (call on logout).
  Future<void> clearAll() async {
    _students = [];
    _selectedStudent = null;
    _errorMessage = null;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_selectedStudentKey);
  }

  String getStudentDisplayName(StudentInfo student) {
    return '${student.classInfo.name} (Roll: ${student.rollNo})';
  }
}
