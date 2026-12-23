/// Attendance response model
class AttendanceResponse {
  final String parentName;
  final String schoolName;
  final int totalStudents;
  final String monthName;
  final int year;
  final List<ChildAttendance> childrenAttendance;

  AttendanceResponse({
    required this.parentName,
    required this.schoolName,
    required this.totalStudents,
    required this.monthName,
    required this.year,
    required this.childrenAttendance,
  });

  factory AttendanceResponse.fromJson(Map<String, dynamic> json) {
    return AttendanceResponse(
      parentName: json['parent_name']?.toString() ?? '',
      schoolName: json['school_name']?.toString() ?? '',
      totalStudents: _asInt(json['total_students']),
      monthName: json['month_name']?.toString() ?? '',
      year: _asInt(json['year']),
      childrenAttendance: (json['children_attendance'] as List? ?? const [])
          .whereType<Map>()
          .map(
            (item) => ChildAttendance.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(),
    );
  }
}

class ChildAttendance {
  final String studentName;
  final String studentId;
  final String classInfo;
  final AttendanceSummary summary;
  final List<AttendanceLog> attendanceLog;

  ChildAttendance({
    required this.studentName,
    required this.studentId,
    required this.classInfo,
    required this.summary,
    required this.attendanceLog,
  });

  factory ChildAttendance.fromJson(Map<String, dynamic> json) {
    return ChildAttendance(
      studentName: json['student_name']?.toString() ?? '',
      studentId: json['student_id']?.toString() ?? '',
      classInfo: json['class_info']?.toString() ?? '',
      summary: AttendanceSummary.fromJson(
        json['summary'] is Map
            ? Map<String, dynamic>.from(json['summary'] as Map)
            : const {},
      ),
      attendanceLog: (json['attendance_log'] as List? ?? const [])
          .whereType<Map>()
          .map((log) => AttendanceLog.fromJson(Map<String, dynamic>.from(log)))
          .toList(),
    );
  }
}

class AttendanceSummary {
  final int totalRecords;
  final int present;
  final int absent;
  final int late;
  final String attendanceRate;

  AttendanceSummary({
    required this.totalRecords,
    required this.present,
    required this.absent,
    required this.late,
    required this.attendanceRate,
  });

  factory AttendanceSummary.fromJson(Map<String, dynamic> json) {
    return AttendanceSummary(
      totalRecords: _asInt(json['total_records']),
      present: _asInt(json['present']),
      absent: _asInt(json['absent']),
      late: _asInt(json['late']),
      attendanceRate: json['attendance_rate']?.toString() ?? '0',
    );
  }
}

class AttendanceLog {
  final String date;
  final String status;
  final String remarks;

  AttendanceLog({
    required this.date,
    required this.status,
    required this.remarks,
  });

  factory AttendanceLog.fromJson(Map<String, dynamic> json) {
    return AttendanceLog(
      date: json['date']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      remarks: json['remarks']?.toString() ?? '',
    );
  }
}

int _asInt(dynamic value) =>
    value is int ? value : int.tryParse(value?.toString() ?? '') ?? 0;
