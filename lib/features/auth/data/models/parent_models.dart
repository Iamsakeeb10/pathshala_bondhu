import '../../../teachers/data/models/teacher_model.dart';

int _asInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}

String _asString(dynamic value) {
  if (value == null) return '';
  return value.toString();
}

String? _asNullableString(dynamic value) {
  if (value == null) return null;
  return value.toString();
}

/// Parent login request model
class ParentLoginRequest {
  final String phone;
  final String? parentId;
  final String password;
  final String? deviceId;

  ParentLoginRequest({
    required this.phone,
    this.parentId,
    required this.password,
    this.deviceId,
  });

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{'phone': phone.trim(), 'password': password};
    final trimmedParentId = parentId?.trim();
    if (trimmedParentId != null && trimmedParentId.isNotEmpty) {
      json['parent_id'] = trimmedParentId;
    }
    // Only include device_id if available
    if (deviceId != null && deviceId!.isNotEmpty) {
      json['device_id'] = deviceId;
    }
    return json;
  }
}

/// One parent account shown when a phone number matches several accounts.
class ParentLoginAccount {
  final String parentId;
  final String school;
  final List<String> students;

  const ParentLoginAccount({
    required this.parentId,
    required this.school,
    required this.students,
  });

  factory ParentLoginAccount.fromJson(Map<String, dynamic> json) {
    final rawStudents = json['students'];
    return ParentLoginAccount(
      parentId: _asString(json['parent_id']),
      school: _asString(json['school']),
      students: rawStudents is Iterable
          ? rawStudents
                .where((item) => item != null)
                .map((item) => item.toString().trim())
                .where((item) => item.isNotEmpty)
                .toList(growable: false)
          : const [],
    );
  }

  static List<ParentLoginAccount> listFromJson(dynamic value) {
    if (value is! Iterable) return const [];
    return value
        .whereType<Map>()
        .map(
          (item) =>
              ParentLoginAccount.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList(growable: false);
  }
}

/// Thrown when the phone and password match more than one parent account.
class ParentLoginAmbiguousException implements Exception {
  final String message;
  final List<ParentLoginAccount> accounts;

  const ParentLoginAmbiguousException({
    required this.message,
    required this.accounts,
  });

  @override
  String toString() => message;
}

/// Parent login response model
class ParentLoginResponse {
  final String token;
  final ParentUser parent;

  ParentLoginResponse({required this.token, required this.parent});

  factory ParentLoginResponse.fromJson(Map<String, dynamic> json) {
    return ParentLoginResponse(
      token: json['token'] as String,
      parent: ParentUser.fromJson(json['parent'] as Map<String, dynamic>),
    );
  }
}

/// Parent user model
class ParentUser {
  final int id;
  final String parentUniqueId;
  final String fatherName;
  final String? motherName;
  final String? fatherJob;
  final String? motherJob;
  final String parentPhone;
  final String? address;
  final SchoolInfo? school;
  final String createdAt;
  final String updatedAt;

  ParentUser({
    required this.id,
    required this.parentUniqueId,
    required this.fatherName,
    this.motherName,
    this.fatherJob,
    this.motherJob,
    required this.parentPhone,
    this.address,
    this.school,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ParentUser.fromJson(Map<String, dynamic> json) {
    return ParentUser(
      id: _asInt(json['id']),
      parentUniqueId: _asString(json['parent_unique_id']),
      fatherName: _asString(json['father_name']),
      motherName: _asNullableString(json['mother_name']),
      fatherJob: _asNullableString(json['father_job']),
      motherJob: _asNullableString(json['mother_job']),
      parentPhone: _asString(json['parent_phone']),
      address: _asNullableString(json['address']),
      school: json['school'] is Map<String, dynamic>
          ? SchoolInfo.fromJson(json['school'] as Map<String, dynamic>)
          : null,
      createdAt: _asString(json['created_at']),
      updatedAt: _asString(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'parent_unique_id': parentUniqueId,
      'father_name': fatherName,
      'mother_name': motherName,
      'father_job': fatherJob,
      'mother_job': motherJob,
      'parent_phone': parentPhone,
      'address': address,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}

/// Student information model
class StudentInfo {
  final int id;
  final String schoolId;
  final String userId;
  final String parentId;
  final String studentId;
  final String classId;
  final String academicSessionId;
  final String rollNo;
  final String? session;
  final String createdAt;
  final String updatedAt;
  final ClassInfo classInfo;
  final AcademicSession academicSession;
  final StudentUser? user;

  /// Earliest admission date, or the day the student was added.
  /// Monthly fees are owed from this month.
  final String? joinedOn;
  final String? admissionDate;
  final String? leftOn;

  StudentInfo({
    required this.id,
    required this.schoolId,
    required this.userId,
    required this.parentId,
    required this.studentId,
    required this.classId,
    required this.academicSessionId,
    required this.rollNo,
    this.session,
    required this.createdAt,
    required this.updatedAt,
    required this.classInfo,
    required this.academicSession,
    this.user,
    this.joinedOn,
    this.admissionDate,
    this.leftOn,
  });

  factory StudentInfo.fromJson(Map<String, dynamic> json) {
    return StudentInfo(
      id: _asInt(json['id']),
      schoolId: _asString(json['school_id']),
      userId: _asString(json['user_id']),
      parentId: _asString(json['parent_id']),
      studentId: _asString(json['student_id']),
      classId: _asString(json['class_id']),
      academicSessionId: _asString(json['academic_session_id']),
      rollNo: _asString(json['roll_no']),
      session: _asNullableString(json['session']),
      createdAt: _asString(json['created_at']),
      updatedAt: _asString(json['updated_at']),
      classInfo: ClassInfo.fromJson(json['class'] as Map<String, dynamic>),
      academicSession: AcademicSession.fromJson(
        json['academic_session'] as Map<String, dynamic>,
      ),
      user: json['user'] != null
          ? StudentUser.fromJson(json['user'] as Map<String, dynamic>)
          : null,
      joinedOn: _asNullableString(json['joined_on'] ?? json['joinedOn']),
      admissionDate: _asNullableString(
        json['admission_date'] ?? json['admissionDate'],
      ),
      leftOn: _asNullableString(json['left_on'] ?? json['leftOn']),
    );
  }
}

class StudentUser {
  final int id;
  final String schoolId;
  final String name;
  final String email;
  final String? avatar;

  StudentUser({
    required this.id,
    required this.schoolId,
    required this.name,
    required this.email,
    this.avatar,
  });

  factory StudentUser.fromJson(Map<String, dynamic> json) {
    return StudentUser(
      id: _asInt(json['id']),
      schoolId: _asString(json['school_id']),
      name: _asString(json['name']),
      email: _asString(json['email']),
      avatar: _asNullableString(json['avatar']),
    );
  }
}

/// Class information model
class ClassInfo {
  final int id;
  final String schoolId;
  final String name;
  final String numericValue;
  final String? code;
  final String? description;
  final String? academicYear;
  final String? capacity;
  final String createdAt;
  final String updatedAt;

  ClassInfo({
    required this.id,
    required this.schoolId,
    required this.name,
    required this.numericValue,
    this.code,
    this.description,
    this.academicYear,
    this.capacity,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ClassInfo.fromJson(Map<String, dynamic> json) {
    return ClassInfo(
      id: _asInt(json['id']),
      schoolId: _asString(json['school_id']),
      name: _asString(json['name']),
      numericValue: _asString(json['numeric_value']),
      code: _asNullableString(json['code']),
      description: _asNullableString(json['description']),
      academicYear: _asNullableString(json['academic_year']),
      capacity: _asNullableString(json['capacity']),
      createdAt: _asString(json['created_at']),
      updatedAt: _asString(json['updated_at']),
    );
  }
}

/// Academic session model
class AcademicSession {
  final int id;
  final String schoolId;
  final String title;
  final String isCurrent;
  final String createdAt;
  final String updatedAt;

  AcademicSession({
    required this.id,
    required this.schoolId,
    required this.title,
    required this.isCurrent,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AcademicSession.fromJson(Map<String, dynamic> json) {
    return AcademicSession(
      id: _asInt(json['id']),
      schoolId: _asString(json['school_id']),
      title: _asString(json['title']),
      isCurrent: _asString(json['is_current']),
      createdAt: _asString(json['created_at']),
      updatedAt: _asString(json['updated_at']),
    );
  }
}

/// Get students response model
class GetStudentsResponse {
  final List<StudentInfo> students;

  GetStudentsResponse({required this.students});

  factory GetStudentsResponse.fromJson(Map<String, dynamic> json) {
    return GetStudentsResponse(
      students: (json['students'] as List)
          .map(
            (student) => StudentInfo.fromJson(student as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}
