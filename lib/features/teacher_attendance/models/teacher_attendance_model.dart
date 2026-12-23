import 'package:flutter/material.dart';

import '../../../shared/utils/app_colors.dart';

/// User basic model for marked_by field
class UserBasicModel {
  final int id;
  final String schoolId;
  final String name;
  final String email;
  final String? avatar;
  final String? emailVerifiedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserBasicModel({
    required this.id,
    required this.schoolId,
    required this.name,
    required this.email,
    this.avatar,
    this.emailVerifiedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserBasicModel.fromJson(Map<String, dynamic> json) {
    return UserBasicModel(
      id: _asInt(json['id']),
      schoolId: _asString(json['school_id']),
      name: _asString(json['name']),
      email: _asString(json['email']),
      avatar: json['avatar']?.toString(),
      emailVerifiedAt: json['email_verified_at']?.toString(),
      createdAt: _asDate(json['created_at']),
      updatedAt: _asDate(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'school_id': schoolId,
      'name': name,
      'email': email,
      'avatar': avatar,
      'email_verified_at': emailVerifiedAt,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

/// Teacher basic model
class TeacherBasicModel {
  final int id;
  final String schoolId;
  final String userId;
  final String department;
  final String? specialization;
  final DateTime hireDate;
  final String? bio;
  final DateTime createdAt;
  final DateTime updatedAt;
  final UserBasicModel user;

  TeacherBasicModel({
    required this.id,
    required this.schoolId,
    required this.userId,
    required this.department,
    this.specialization,
    required this.hireDate,
    this.bio,
    required this.createdAt,
    required this.updatedAt,
    required this.user,
  });

  String get fullName => user.name;
  String get email => user.email;
  String? get avatar => user.avatar;
  String get displayDepartment =>
      specialization != null && specialization!.isNotEmpty
      ? "$department - $specialization"
      : department;

  factory TeacherBasicModel.fromJson(Map<String, dynamic> json) {
    return TeacherBasicModel(
      id: _asInt(json['id']),
      schoolId: _asString(json['school_id']),
      userId: _asString(json['user_id']),
      department: _asString(json['department']),
      specialization: json['specialization']?.toString(),
      hireDate: _asDate(json['hire_date']),
      bio: json['bio']?.toString(),
      createdAt: _asDate(json['created_at']),
      updatedAt: _asDate(json['updated_at']),
      user: UserBasicModel.fromJson(_asMap(json['user'])),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'school_id': schoolId,
      'user_id': userId,
      'department': department,
      'specialization': specialization,
      'hire_date': hireDate.toIso8601String(),
      'bio': bio,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'user': user.toJson(),
    };
  }
}

/// School basic model
class SchoolBasicModel {
  final int id;
  final String schoolId;
  final bool isActive;
  final String name;
  final String email;
  final String phone;
  final String address;

  SchoolBasicModel({
    required this.id,
    required this.schoolId,
    required this.isActive,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
  });

  factory SchoolBasicModel.fromJson(Map<String, dynamic> json) {
    return SchoolBasicModel(
      id: _asInt(json['id']),
      schoolId: _asString(json['school_id']),
      isActive:
          json['is_active'] == true ||
          json['is_active'] == 1 ||
          json['is_active'].toString() == 'true',
      name: _asString(json['name']),
      email: _asString(json['email']),
      phone: _asString(json['phone']),
      address: _asString(json['address']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'school_id': schoolId,
      'is_active': isActive,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
    };
  }
}

/// Academic session model
class AcademicSessionModel {
  final int id;
  final String schoolId;
  final String title;
  final String isCurrent;
  final DateTime createdAt;
  final DateTime updatedAt;

  AcademicSessionModel({
    required this.id,
    required this.schoolId,
    required this.title,
    required this.isCurrent,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AcademicSessionModel.fromJson(Map<String, dynamic> json) {
    return AcademicSessionModel(
      id: _asInt(json['id']),
      schoolId: _asString(json['school_id']),
      title: _asString(json['title']),
      isCurrent: _isCurrentFlag(json['is_current']),
      createdAt: _asDate(json['created_at']),
      updatedAt: _asDate(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'school_id': schoolId,
      'title': title,
      'is_current': isCurrent,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

/// Teacher attendance model
class TeacherAttendanceModel {
  final int id;
  final String schoolId;
  final String academicSessionId;
  final String teacherId;
  final DateTime date;
  final String? checkInTime;
  final String? checkOutTime;
  final String status;
  final String? remarks;
  final DateTime createdAt;
  final DateTime updatedAt;
  final TeacherBasicModel teacher;
  final UserBasicModel? markedBy;
  final SchoolBasicModel? school;
  final AcademicSessionModel? academicSession;

  TeacherAttendanceModel({
    required this.id,
    required this.schoolId,
    required this.academicSessionId,
    required this.teacherId,
    required this.date,
    this.checkInTime,
    this.checkOutTime,
    required this.status,
    this.remarks,
    required this.createdAt,
    required this.updatedAt,
    required this.teacher,
    this.markedBy,
    this.school,
    this.academicSession,
  });

  // Helper methods
  bool get isPresent => status.toLowerCase() == 'present';
  bool get isAbsent => status.toLowerCase() == 'absent';
  bool get isLeave => status.toLowerCase() == 'leave';
  bool get isPending => status.toLowerCase() == 'pending';
  bool get hasCheckOut => checkOutTime != null && checkOutTime!.isNotEmpty;

  Color getStatusColor(bool isDarkMode) {
    if (isPresent) {
      return isDarkMode ? AppColors.lightSage : AppColors.primary;
    } else if (isAbsent) {
      return isDarkMode ? AppColors.softRed : AppColors.error;
    } else if (isLeave) {
      return AppColors.mutedGreenGray;
    } else {
      return isDarkMode ? AppColors.textDarkSecondary : AppColors.textSecondary;
    }
  }

  Color getStatusBackgroundColor(bool isDarkMode) {
    if (isPresent) {
      return AppColors.primary.withValues(alpha: isDarkMode ? 0.2 : 0.12);
    } else if (isAbsent) {
      return AppColors.error.withValues(alpha: isDarkMode ? 0.2 : 0.12);
    } else if (isLeave) {
      return AppColors.lightSage.withValues(alpha: isDarkMode ? 0.2 : 1);
    } else {
      return isDarkMode ? AppColors.borderDark : AppColors.grey100;
    }
  }

  String getStatusLabel(String Function(String) translate) {
    if (isPresent) return translate('present');
    if (isAbsent) return translate('absent');
    if (isLeave) return translate('leave');
    return translate('pending');
  }

  factory TeacherAttendanceModel.fromJson(Map<String, dynamic> json) {
    return TeacherAttendanceModel(
      id: _asInt(json['id']),
      schoolId: _asString(json['school_id']),
      academicSessionId: _asString(json['academic_session_id']),
      teacherId: _asString(json['teacher_id']),
      date: _asDate(json['date']),
      checkInTime: json['check_in_time']?.toString(),
      checkOutTime: json['check_out_time']?.toString(),
      status: _asString(json['status']),
      remarks: json['remarks']?.toString(),
      createdAt: _asDate(json['created_at']),
      updatedAt: _asDate(json['updated_at']),
      teacher: TeacherBasicModel.fromJson(_asMap(json['teacher'])),
      markedBy: json['marked_by'] is Map
          ? UserBasicModel.fromJson(_asMap(json['marked_by']))
          : null,
      school: json['school'] is Map
          ? SchoolBasicModel.fromJson(_asMap(json['school']))
          : null,
      academicSession: json['academic_session'] is Map
          ? AcademicSessionModel.fromJson(_asMap(json['academic_session']))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'school_id': schoolId,
      'academic_session_id': academicSessionId,
      'teacher_id': teacherId,
      'date': date.toIso8601String(),
      'check_in_time': checkInTime,
      'check_out_time': checkOutTime,
      'status': status,
      'remarks': remarks,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'teacher': teacher.toJson(),
      'marked_by': markedBy?.toJson(),
      'school': school?.toJson(),
      'academic_session': academicSession?.toJson(),
    };
  }

  /// Create a pending attendance model for teachers without attendance
  static TeacherAttendanceModel createPending({
    required TeacherBasicModel teacher,
    required DateTime date,
  }) {
    return TeacherAttendanceModel(
      id: -1,
      schoolId: teacher.schoolId,
      academicSessionId: '0',
      teacherId: teacher.id.toString(),
      date: date,
      status: 'pending',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      teacher: teacher,
    );
  }
}

int _asInt(dynamic value) =>
    value is int ? value : int.tryParse(value?.toString() ?? '') ?? 0;

String _asString(dynamic value) => value?.toString() ?? '';

DateTime _asDate(dynamic value) =>
    DateTime.tryParse(value?.toString() ?? '') ??
    DateTime.fromMillisecondsSinceEpoch(0);

String _isCurrentFlag(dynamic value) {
  if (value == true || value == 1) return '1';
  final text = value?.toString().trim().toLowerCase() ?? '';
  return (text == '1' || text == 'true') ? '1' : '0';
}

Map<String, dynamic> _asMap(dynamic value) =>
    value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};
