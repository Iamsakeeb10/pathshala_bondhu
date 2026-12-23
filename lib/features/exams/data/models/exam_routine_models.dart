/// Exam routine response model
class ExamRoutineResponse {
  final String parentName;
  final String schoolName;
  final int totalStudents;
  final List<ChildExamRoutine> childrenExamRoutines;

  ExamRoutineResponse({
    required this.parentName,
    required this.schoolName,
    required this.totalStudents,
    required this.childrenExamRoutines,
  });

  factory ExamRoutineResponse.fromJson(Map<String, dynamic> json) {
    return ExamRoutineResponse(
      parentName: json['parent_name']?.toString() ?? '',
      schoolName: json['school_name']?.toString() ?? '',
      totalStudents: _asInt(json['total_students']),
      childrenExamRoutines:
          (json['children_exam_routines'] as List? ?? const [])
              .whereType<Map>()
              .map(
                (item) =>
                    ChildExamRoutine.fromJson(Map<String, dynamic>.from(item)),
              )
              .toList(),
    );
  }
}

/// Child exam routine model
class ChildExamRoutine {
  final String studentName;
  final String studentId;
  final String classInfo;
  final String academicSession;
  final List<ExamEntry> examRoutines;

  ChildExamRoutine({
    required this.studentName,
    required this.studentId,
    required this.classInfo,
    required this.academicSession,
    required this.examRoutines,
  });

  factory ChildExamRoutine.fromJson(Map<String, dynamic> json) {
    return ChildExamRoutine(
      studentName: json['student_name']?.toString() ?? '',
      studentId: json['student_id']?.toString() ?? '',
      classInfo: json['class_info']?.toString() ?? '',
      academicSession: json['academic_session']?.toString() ?? '',
      examRoutines: (json['exam_routines'] as List? ?? const [])
          .whereType<Map>()
          .map((exam) => ExamEntry.fromJson(Map<String, dynamic>.from(exam)))
          .toList(),
    );
  }
}

/// Exam entry model
class ExamEntry {
  final String examName;
  final String subject;
  final String date;
  final String startTime;
  final String endTime;
  final String roomNumber;

  ExamEntry({
    required this.examName,
    required this.subject,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.roomNumber,
  });

  factory ExamEntry.fromJson(Map<String, dynamic> json) {
    return ExamEntry(
      examName: json['exam_name']?.toString() ?? '',
      subject: json['subject']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      startTime: json['start_time']?.toString() ?? '',
      endTime: json['end_time']?.toString() ?? '',
      roomNumber: json['room_number']?.toString() ?? '',
    );
  }
}

int _asInt(dynamic value) =>
    value is int ? value : int.tryParse(value?.toString() ?? '') ?? 0;
