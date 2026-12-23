import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/auth/data/models/parent_models.dart';
import '../../features/students/provider/student_provider.dart';

/// Selected child name for [CustomAppBar] subtitles.
String? selectedChildName(BuildContext context) {
  final name = context.watch<StudentProvider>().selectedStudent?.user?.name;
  if (name == null || name.trim().isEmpty) return null;
  return name.trim();
}

/// Normalizes API student identifiers that may arrive as strings or numbers.
String childRecordId(dynamic value) {
  if (value == null) return '';
  return value.toString().trim();
}

/// True when [recordStudentId] belongs to [student].
///
/// Parent record APIs may send the public `student_id`, the database `id`, or
/// the linked `user_id`. Matching all three keeps child switching in sync.
bool recordMatchesStudent(String? recordStudentId, StudentInfo student) {
  final id = childRecordId(recordStudentId);
  if (id.isEmpty) return false;
  return id == student.studentId.trim() ||
      id == student.id.toString() ||
      id == student.userId.trim();
}

/// Records for the currently selected child.
///
/// Prefers an exact public `student_id` match, then falls back to the other
/// identifiers used by parent record payloads.
List<T> recordsForSelectedChild<T>({
  required List<T> records,
  required StudentInfo? selected,
  required String Function(T item) studentIdOf,
}) {
  if (selected == null) return records;

  final selectedPublicId = selected.studentId.trim();
  if (selectedPublicId.isNotEmpty) {
    final exact = records
        .where((item) => childRecordId(studentIdOf(item)) == selectedPublicId)
        .toList();
    if (exact.isNotEmpty) return exact;
  }

  return records
      .where((item) => recordMatchesStudent(studentIdOf(item), selected))
      .toList();
}
