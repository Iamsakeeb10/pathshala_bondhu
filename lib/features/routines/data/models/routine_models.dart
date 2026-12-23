/// Class routine response model
class RoutineResponse {
  final String parentName;
  final String schoolName;
  final int totalStudents;
  final List<ChildRoutine> childrenRoutines;

  RoutineResponse({
    required this.parentName,
    required this.schoolName,
    required this.totalStudents,
    required this.childrenRoutines,
  });

  factory RoutineResponse.fromJson(Map<String, dynamic> json) {
    return RoutineResponse(
      parentName: json['parent_name']?.toString() ?? '',
      schoolName: json['school_name']?.toString() ?? '',
      totalStudents: _asInt(json['total_students']),
      childrenRoutines: (json['children_routines'] as List? ?? const [])
          .whereType<Map>()
          .map((item) => ChildRoutine.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
    );
  }
}

/// Child routine model
class ChildRoutine {
  final String studentName;
  final String studentId;
  final String classInfo;
  final String academicSession;
  final List<RoutineEntry> routines;

  ChildRoutine({
    required this.studentName,
    required this.studentId,
    required this.classInfo,
    required this.academicSession,
    required this.routines,
  });

  factory ChildRoutine.fromJson(Map<String, dynamic> json) {
    return ChildRoutine(
      studentName: json['student_name']?.toString() ?? '',
      studentId: json['student_id']?.toString() ?? '',
      classInfo: json['class_info']?.toString() ?? '',
      academicSession: json['academic_session']?.toString() ?? '',
      routines: (json['routines'] as List? ?? const [])
          .whereType<Map>()
          .map(
            (routine) =>
                RoutineEntry.fromJson(Map<String, dynamic>.from(routine)),
          )
          .toList(),
    );
  }
}

/// Routine entry model
class RoutineEntry {
  final String day;
  final String startTime;
  final String endTime;
  final String subject;
  final String teacherName;
  final String roomNumber;

  RoutineEntry({
    required this.day,
    required this.startTime,
    required this.endTime,
    required this.subject,
    required this.teacherName,
    required this.roomNumber,
  });

  factory RoutineEntry.fromJson(Map<String, dynamic> json) {
    return RoutineEntry(
      day: json['day']?.toString() ?? '',
      startTime: json['start_time']?.toString() ?? '',
      endTime: json['end_time']?.toString() ?? '',
      subject: json['subject']?.toString() ?? '',
      teacherName: json['teacher_name']?.toString() ?? '',
      roomNumber: json['room_number']?.toString() ?? '',
    );
  }
}

int _asInt(dynamic value) =>
    value is int ? value : int.tryParse(value?.toString() ?? '') ?? 0;
