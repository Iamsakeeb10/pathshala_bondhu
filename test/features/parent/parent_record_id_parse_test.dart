import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/features/attendance/data/models/attendance_models.dart';
import 'package:pathshala_bondhu/features/auth/data/models/parent_models.dart';
import 'package:pathshala_bondhu/features/books/data/models/books_models.dart';
import 'package:pathshala_bondhu/features/diary/data/models/parent_diary_model.dart';
import 'package:pathshala_bondhu/features/exams/data/models/exam_routine_models.dart';
import 'package:pathshala_bondhu/features/fees/data/models/fees_models.dart';
import 'package:pathshala_bondhu/features/routines/data/models/routine_models.dart';

void main() {
  test('parent child records accept numeric student_id values', () {
    final student = StudentInfo.fromJson({
      'id': 21,
      'school_id': 3,
      'user_id': 62,
      'parent_id': 21,
      'student_id': 61020264,
      'class_id': 9,
      'academic_session_id': 4,
      'roll_no': 55,
      'created_at': '2026-12-10',
      'updated_at': '2026-12-10',
      'class': {
        'id': 9,
        'school_id': 3,
        'name': 'Class Five',
        'numeric_value': 5,
        'created_at': '2026-01-30',
        'updated_at': '2026-01-30',
      },
      'academic_session': {
        'id': 4,
        'school_id': 3,
        'title': '2026',
        'is_current': 1,
        'created_at': '2026-01-30',
        'updated_at': '2026-01-30',
      },
      'user': {
        'id': 62,
        'school_id': 3,
        'name': 'Dummy Student',
        'email': '61020264@.com',
      },
    });
    expect(student.studentId, '61020264');

    final attendance = ChildAttendance.fromJson({
      'student_name': 'Dummy Student',
      'student_id': 61020264,
      'class_info': 'Class Five',
      'summary': {
        'total_records': 1,
        'present': 1,
        'absent': 0,
        'late': 0,
        'attendance_rate': '100%',
      },
      'attendance_log': [
        {'date': '2026-12-01', 'status': 'present', 'remarks': ''},
      ],
    });
    expect(attendance.studentId, student.studentId);

    final fees = ChildFees.fromJson({
      'student_name': 'Dummy Student',
      'student_id': 61020264,
      'class_info': 'Class Five',
      'total_paid_year': 0,
      'monthly_breakdown': <Map<String, dynamic>>[],
    });
    expect(fees.studentId, student.studentId);

    final books = ChildBookList.fromJson({
      'student_name': 'Dummy Student',
      'student_id': 61020264,
      'class_info': 'Class Five',
      'academic_session': '2026',
      'books': <Map<String, dynamic>>[],
    });
    expect(books.studentId, student.studentId);

    final routine = ChildRoutine.fromJson({
      'student_name': 'Dummy Student',
      'student_id': 61020264,
      'class_info': 'Class Five',
      'academic_session': '2026',
      'routines': <Map<String, dynamic>>[],
    });
    expect(routine.studentId, student.studentId);

    final exam = ChildExamRoutine.fromJson({
      'student_name': 'Dummy Student',
      'student_id': 61020264,
      'class_info': 'Class Five',
      'academic_session': '2026',
      'exam_routines': <Map<String, dynamic>>[],
    });
    expect(exam.studentId, student.studentId);

    final diary = ParentChildDiary.fromJson({
      'student_name': 'Dummy Student',
      'student_id': 61020264,
      'class_info': 'Class Five',
      'academic_session': '2026',
      'diaries': <Map<String, dynamic>>[],
    });
    expect(diary.studentId, student.studentId);
  });
}
