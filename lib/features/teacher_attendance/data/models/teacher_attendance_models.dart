class TeacherAcademicSession {
  final int id;
  final String title;
  final String isCurrent;

  TeacherAcademicSession({
    required this.id,
    required this.title,
    required this.isCurrent,
  });

  factory TeacherAcademicSession.fromJson(Map<String, dynamic> json) {
    return TeacherAcademicSession(
      id: _asInt(json['id']),
      title: _asString(json['title']),
      isCurrent: _isCurrentFlag(json['is_current']),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TeacherAcademicSession &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class TeacherClass {
  final int id;
  final String name;
  final String numericValue;

  TeacherClass({
    required this.id,
    required this.name,
    required this.numericValue,
  });

  factory TeacherClass.fromJson(Map<String, dynamic> json) {
    return TeacherClass(
      id: _asInt(json['id']),
      name: _asString(json['name']),
      numericValue: _asString(json['numeric_value']),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TeacherClass &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class TeacherStudent {
  final int id;
  final String studentId; // e.g. "83740280"
  final String rollNo;
  final UserInfo user;

  TeacherStudent({
    required this.id,
    required this.studentId,
    required this.rollNo,
    required this.user,
  });

  factory TeacherStudent.fromJson(Map<String, dynamic> json) {
    return TeacherStudent(
      id: _asInt(json['id']),
      studentId: _asString(json['student_id']),
      rollNo: _asString(json['roll_no']),
      user: UserInfo.fromJson(_asMap(json['user'])),
    );
  }
}

class UserInfo {
  final int id;
  final String name;
  final String? avatar;
  final String? email;

  UserInfo({required this.id, required this.name, this.avatar, this.email});

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      id: _asInt(json['id']),
      name: _asString(json['name']),
      avatar: json['avatar']?.toString(),
      email: json['email']?.toString(),
    );
  }
}

class AttendanceSubmissionEntry {
  final int studentId;
  final String status; // 'present' or 'absent'
  final String? remarks;

  AttendanceSubmissionEntry({
    required this.studentId,
    required this.status,
    this.remarks,
  });

  Map<String, dynamic> toJson() {
    return {'student_id': studentId, 'status': status, 'remarks': remarks};
  }
}

class AttendanceSubmissionPayload {
  final int classId;
  final int academicSessionId;
  final String date;
  final List<AttendanceSubmissionEntry> attendances;

  AttendanceSubmissionPayload({
    required this.classId,
    required this.academicSessionId,
    required this.date,
    required this.attendances,
  });

  Map<String, dynamic> toJson() {
    return {
      'class_id': classId,
      'academic_session_id': academicSessionId,
      'date': date,
      'attendances': attendances.map((e) => e.toJson()).toList(),
    };
  }
}

class AttendanceHistoryRecord {
  final int id;
  final String status; // 'present' or 'absent'
  final String? remarks;
  final String date;
  final TeacherStudent student; // Nested student object
  final UserInfo? markedBy; // Nested user object

  AttendanceHistoryRecord({
    required this.id,
    required this.status,
    this.remarks,
    required this.date,
    required this.student,
    this.markedBy,
  });

  factory AttendanceHistoryRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceHistoryRecord(
      id: _asInt(json['id']),
      status: _asString(json['status']),
      remarks: json['remarks']?.toString(),
      date: _asString(json['date']),
      student: TeacherStudent.fromJson(_asMap(json['student'])),
      markedBy: json['marked_by'] is Map
          ? UserInfo.fromJson(_asMap(json['marked_by']))
          : null, // marked_by can be int ID in some responses or object? Spec says object in history list.
    );
  }
}

class TeacherSubject {
  final int id;
  final String name;
  final String? code;
  final String? maxMarks;

  TeacherSubject({
    required this.id,
    required this.name,
    this.code,
    this.maxMarks,
  });

  factory TeacherSubject.fromJson(Map<String, dynamic> json) {
    return TeacherSubject(
      id: _asInt(json['id']),
      name: _asString(json['name']),
      code: json['code'],
      maxMarks: json['max_marks']?.toString(),
    );
  }
}

int _asInt(dynamic value) =>
    value is int ? value : int.tryParse(value?.toString() ?? '') ?? 0;

String _asString(dynamic value) => value?.toString() ?? '';

String _isCurrentFlag(dynamic value) {
  if (value == true || value == 1) return '1';
  final text = value?.toString().trim().toLowerCase() ?? '';
  return (text == '1' || text == 'true') ? '1' : '0';
}

Map<String, dynamic> _asMap(dynamic value) =>
    value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};
