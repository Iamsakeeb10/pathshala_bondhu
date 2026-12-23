/// Result response model (similar to FeesResponse)
class ResultResponse {
  final String parentName;
  final String schoolName;
  final int totalStudents;
  final List<ChildResult> childrenResults;

  ResultResponse({
    required this.parentName,
    required this.schoolName,
    required this.totalStudents,
    required this.childrenResults,
  });

  factory ResultResponse.fromJson(Map<String, dynamic> json) {
    final children = _firstValue(json, const [
      'children_results',
      'childrenResults',
      'children',
      'results',
    ]);
    return ResultResponse(
      parentName: _firstString(json, const ['parent_name', 'parentName']) ?? '',
      schoolName: _firstString(json, const ['school_name', 'schoolName']) ?? '',
      totalStudents: _asDouble(
        _firstValue(json, const ['total_students', 'totalStudents']),
      ).toInt(),
      childrenResults: children is List
          ? children
                .whereType<Map>()
                .map(
                  (item) =>
                      ChildResult.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList()
          : [],
    );
  }
}

/// Individual child result model
class ChildResult {
  final String studentName;
  final String studentId;
  final String classInfo;
  final String academicSession;
  final List<ExamResult> exams;
  final List<SemesterResult> semesterResults;
  final List<SemesterResult> annualResults;

  ChildResult({
    required this.studentName,
    required this.studentId,
    required this.classInfo,
    required this.academicSession,
    required this.exams,
    this.semesterResults = const [],
    this.annualResults = const [],
  });

  SemesterResult? get annualResult =>
      annualResults.isEmpty ? null : annualResults.first;

  factory ChildResult.fromJson(Map<String, dynamic> json) {
    final semesterRaw = _firstValue(json, const [
      'semester_results',
      'semesterResults',
      'semesters',
    ]);
    final annualRaw =
        _firstValue(json, const [
          'annual_result',
          'annual_results',
          'annualResult',
          'annual',
        ]) ??
        _nestedAnnual(semesterRaw);
    return ChildResult(
      studentName:
          _firstString(json, const ['student_name', 'studentName', 'name']) ??
          '',
      studentId:
          _firstString(json, const ['student_id', 'studentId', 'id']) ?? '',
      classInfo: _classInfo(json),
      academicSession:
          _firstString(json, const [
            'academic_session',
            'academicSession',
            'session',
            'academic_year',
          ]) ??
          '',
      exams: _parseExams(
        _firstValue(json, const ['exams', 'exam_results', 'examResults']),
      ),
      semesterResults: _parseSemesterResults(semesterRaw),
      annualResults: _parseAnnualResults(annualRaw),
    );
  }
}

/// True when a semester or annual card repeats an exam already listed.
bool resultRepeatsExam(SemesterResult result, List<ExamResult> exams) {
  for (final exam in exams) {
    if (_sameExamContent(exam, result)) return true;
  }
  return false;
}

/// Semester cards that are not already shown as an exam.
List<SemesterResult> uniqueSemesterResults(ChildResult child) {
  return child.semesterResults
      .where((result) => !resultRepeatsExam(result, child.exams))
      .toList();
}

/// Annual cards that are not already shown as an exam or semester.
List<SemesterResult> uniqueAnnualResults(
  ChildResult child,
  List<SemesterResult> shownSemesters,
) {
  return child.annualResults.where((result) {
    if (resultRepeatsExam(result, child.exams)) return false;
    for (final semester in shownSemesters) {
      if (_sameSemesterContent(semester, result)) return false;
    }
    return true;
  }).toList();
}

bool _sameExamContent(ExamResult exam, SemesterResult result) {
  final sameGpa = (exam.averageGpa - result.averageGpa).abs() < 0.001;
  if (!sameGpa) return false;
  if (exam.subjects.isNotEmpty && result.subjects.isNotEmpty) {
    return _sameSubjectMarks(exam.subjects, result.subjects);
  }
  final resultName = result.name.trim();
  final sameName = resultName.isEmpty || resultName == exam.examName.trim();
  final sameTotal =
      result.totalMarks == 0 || exam.totalMarks == result.totalMarks.round();
  return sameName && sameTotal;
}

bool _sameSemesterContent(SemesterResult left, SemesterResult right) {
  final sameGpa = (left.averageGpa - right.averageGpa).abs() < 0.001;
  if (!sameGpa) return false;
  if (left.subjects.isNotEmpty && right.subjects.isNotEmpty) {
    return _sameSubjectMarks(left.subjects, right.subjects);
  }
  final leftName = left.name.trim();
  final rightName = right.name.trim();
  final sameName =
      leftName.isEmpty || rightName.isEmpty || leftName == rightName;
  final sameTotal =
      left.totalMarks == 0 ||
      right.totalMarks == 0 ||
      left.totalMarks == right.totalMarks;
  return sameName && sameTotal;
}

bool _sameSubjectMarks(List<SubjectResult> left, List<SubjectResult> right) {
  if (left.length != right.length) return false;
  final unused = [...right];
  for (final subject in left) {
    final index = unused.indexWhere(
      (other) =>
          other.subject.trim() == subject.subject.trim() &&
          other.marksValue == subject.marksValue,
    );
    if (index < 0) return false;
    unused.removeAt(index);
  }
  return unused.isEmpty;
}

dynamic _nestedAnnual(dynamic semesterRaw) {
  if (semesterRaw is! Map) return null;
  final map = Map<String, dynamic>.from(semesterRaw);
  return map['annual'] ?? map['annual_result'] ?? map['annual_results'];
}

/// Individual exam result model
class ExamResult {
  final String examName;
  final int totalMarks;
  final double averageGpa;
  final String status;
  final List<SubjectResult> subjects;

  ExamResult({
    required this.examName,
    required this.totalMarks,
    required this.averageGpa,
    required this.status,
    required this.subjects,
  });

  factory ExamResult.fromJson(Map<String, dynamic> json) {
    return ExamResult(
      examName:
          _firstString(json, const [
            'exam_name',
            'examName',
            'name',
            'title',
          ]) ??
          '',
      totalMarks: _asDouble(
        _firstValue(json, const ['total_marks', 'full_marks', 'max_marks']),
      ).toInt(),
      averageGpa: _asDouble(
        _firstValue(json, const [
          'average_gpa',
          'averageGpa',
          'gpa',
          'grade_point_average',
        ]),
      ),
      status: _firstString(json, const ['status', 'result_status']) ?? '',
      subjects: _parseSubjects(
        _firstValue(json, const ['subjects', 'subject_results']),
      ),
    );
  }
}

/// Semester or annual result model
class SemesterResult {
  final String name;
  final double totalMarks;
  final double? obtainedMarks;
  final double averageGpa;
  final String status;
  final List<SubjectResult> subjects;
  final double? weight;
  final double? percentage;

  SemesterResult({
    required this.name,
    required this.totalMarks,
    this.obtainedMarks,
    required this.averageGpa,
    required this.status,
    required this.subjects,
    this.weight,
    this.percentage,
  });

  String get semesterName => name;

  factory SemesterResult.fromJson(Map<String, dynamic> json) {
    final merged = <String, dynamic>{...json};
    for (final nestedKey in const [
      'result',
      'summary',
      'details',
      'annual',
      'semester',
    ]) {
      final nested = json[nestedKey];
      if (nested is Map) {
        merged.addAll(Map<String, dynamic>.from(nested));
      }
    }

    final subjects = _parseSubjects(
      _firstValue(merged, const [
        'subjects',
        'subject_results',
        'subject_wise_results',
        'subject_marks',
        'details',
      ]),
    );

    final rawTotal = _firstValue(merged, const [
      'total_marks',
      'full_marks',
      'max_marks',
      'total_full_marks',
      'total',
    ]);
    final rawObtained = _firstValue(merged, const [
      'obtained_marks',
      'marks_obtained',
      'obtained',
      'total_obtained',
      'total_obtained_marks',
    ]);

    var totalMarks = _asDouble(rawTotal);
    final obtainedMarks = rawObtained == null ? null : _asDouble(rawObtained);
    if (rawTotal == null && obtainedMarks != null) {
      totalMarks = obtainedMarks;
    } else if (rawTotal == null && subjects.isNotEmpty) {
      totalMarks = subjects.fold<double>(
        0,
        (sum, subject) => sum + subject.marksValue,
      );
    }

    var averageGpa = _asDouble(
      _firstValue(merged, const [
        'average_gpa',
        'averageGpa',
        'gpa',
        'average_grade_point',
        'grade_point',
        'grade_point_average',
        'result_gpa',
      ]),
    );
    if (averageGpa == 0 && subjects.isNotEmpty) {
      final values = subjects.map((subject) => subject.gpaValue).toList();
      averageGpa = values.reduce((a, b) => a + b) / values.length;
    }

    final rawWeight = _firstValue(merged, const [
      'weight',
      'semester_weight',
      'semesterWeight',
    ]);
    final rawPercentage = _firstValue(merged, const [
      'percentage',
      'percent',
      'obtained_percentage',
    ]);

    return SemesterResult(
      name: _resultName(json),
      totalMarks: totalMarks,
      obtainedMarks: obtainedMarks,
      averageGpa: averageGpa,
      status:
          _firstString(merged, const [
            'status',
            'result',
            'result_status',
            'pass_status',
          ]) ??
          '',
      subjects: subjects,
      weight: rawWeight == null ? null : _asDouble(rawWeight),
      percentage: rawPercentage == null ? null : _asDouble(rawPercentage),
    );
  }
}

/// Subject-wise result model
class SubjectResult {
  final String subject;
  final String marks;
  final String grade;
  final String gpa;

  SubjectResult({
    required this.subject,
    required this.marks,
    required this.grade,
    required this.gpa,
  });

  factory SubjectResult.fromJson(Map<String, dynamic> json) {
    return SubjectResult(
      subject:
          _firstString(json, const [
            'subject',
            'subject_name',
            'subjectName',
            'name',
            'title',
          ]) ??
          '',
      marks:
          _firstString(json, const [
            'marks',
            'mark',
            'obtained_marks',
            'marks_obtained',
            'score',
          ]) ??
          '0',
      grade:
          _firstString(json, const [
            'grade',
            'grade_name',
            'letter_grade',
            'grade_letter',
          ]) ??
          '',
      gpa:
          _firstString(json, const [
            'gpa',
            'grade_point',
            'grade_point_average',
          ]) ??
          '0',
    );
  }

  double get marksValue => double.tryParse(marks) ?? 0.0;
  double get gpaValue => double.tryParse(gpa) ?? 0.0;
}

dynamic _firstValue(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value != null) return value;
  }
  return null;
}

String? _firstString(Map<String, dynamic> json, List<String> keys) {
  final value = _firstValue(json, keys);
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

double _asDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim()) ?? 0;
  return 0;
}

String _resultName(Map<String, dynamic> json) {
  final direct = _firstString(json, const [
    'semester_name',
    'annual_name',
    'name',
    'title',
    'label',
    'exam_name',
  ]);
  if (direct != null) return direct;

  final semester = json['semester'];
  if (semester is String) {
    final text = semester.trim();
    if (text.isNotEmpty) return text;
  } else if (semester is Map) {
    final map = Map<String, dynamic>.from(semester);
    final nested = _firstString(map, const [
      'semester_name',
      'name',
      'title',
      'label',
    ]);
    if (nested != null) return nested;
  }
  return '';
}

List<SubjectResult> _parseSubjects(dynamic raw) {
  if (raw is List) {
    return raw
        .whereType<Map>()
        .map((item) => SubjectResult.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }
  if (raw is Map) {
    final map = Map<String, dynamic>.from(raw);
    for (final key in const [
      'subjects',
      'subject_results',
      'subject_wise_results',
      'data',
      'items',
      'results',
    ]) {
      final value = map[key];
      if (value is List) return _parseSubjects(value);
    }
    if (!_looksLikeSubject(map)) {
      final results = <SubjectResult>[];
      map.forEach((key, value) {
        if (value is Map) {
          final item = Map<String, dynamic>.from(value);
          item.putIfAbsent('subject', () => key);
          results.add(SubjectResult.fromJson(item));
        }
      });
      if (results.isNotEmpty) return results;
    }
    return [SubjectResult.fromJson(map)];
  }
  return const [];
}

bool _looksLikeSubject(Map<String, dynamic> map) {
  return const [
    'subject',
    'subject_name',
    'subjectName',
    'name',
    'title',
    'marks',
    'mark',
    'obtained_marks',
    'marks_obtained',
    'score',
    'grade',
    'gpa',
    'grade_point',
  ].any((key) => map[key] != null);
}

List<ExamResult> _parseExams(dynamic raw) {
  if (raw is List) {
    return raw
        .whereType<Map>()
        .map((item) => ExamResult.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }
  if (raw is Map) {
    final map = Map<String, dynamic>.from(raw);
    for (final key in const ['exams', 'results', 'data', 'items']) {
      final value = map[key];
      if (value is List) return _parseExams(value);
    }
  }
  return const [];
}

List<SemesterResult> _parseSemesterResults(dynamic raw) {
  if (raw is Map) {
    final map = Map<String, dynamic>.from(raw);
    if (!_looksLikeResult(map)) {
      for (final key in const [
        'semester_results',
        'semesterResults',
        'semesters',
        'data',
        'results',
        'items',
      ]) {
        final value = map[key];
        if (value is List) return _parseResultList(value);
        if (value is Map) return _parseSemesterResults(value);
      }
      return _parseKeyedResults(map);
    }
  }
  return _parseResultList(raw);
}

List<SemesterResult> _parseAnnualResults(dynamic raw) {
  if (raw is Map) {
    final map = Map<String, dynamic>.from(raw);
    if (!_looksLikeResult(map)) {
      for (final key in const [
        'annual_result',
        'annualResult',
        'annual',
        'data',
        'results',
        'items',
      ]) {
        final value = map[key];
        if (value is Map) return _parseResultList(value);
        if (value is List) return _parseResultList(value);
      }
      return _parseKeyedResults(map);
    }
  }
  return _parseResultList(raw);
}

List<SemesterResult> _parseResultList(dynamic raw) {
  if (raw is List) {
    return raw
        .whereType<Map>()
        .map((item) => SemesterResult.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }
  if (raw is Map) {
    final map = Map<String, dynamic>.from(raw);
    final nestedList = _firstValue(map, const ['data', 'results', 'items']);
    if (nestedList is List) {
      return _parseResultList(nestedList);
    }
    return [SemesterResult.fromJson(map)];
  }
  return const [];
}

List<SemesterResult> _parseKeyedResults(Map<String, dynamic> map) {
  final results = <SemesterResult>[];
  map.forEach((key, value) {
    if (value is Map) {
      final item = Map<String, dynamic>.from(value);
      if (!_looksLikeResult(item)) return;
      if (_firstString(item, const [
            'semester_name',
            'annual_name',
            'name',
            'title',
            'label',
          ]) ==
          null) {
        item['name'] = key;
      }
      results.add(SemesterResult.fromJson(item));
    }
  });
  return results;
}

bool _looksLikeResult(Map<String, dynamic> map) {
  return const [
    'subjects',
    'subject_results',
    'subject_wise_results',
    'subject_marks',
    'total_marks',
    'full_marks',
    'max_marks',
    'obtained_marks',
    'marks_obtained',
    'average_gpa',
    'averageGpa',
    'gpa',
    'semester_name',
    'semesterName',
    'annual_name',
    'annualName',
    'name',
    'title',
    'label',
    'exam_name',
    'status',
    'result',
    'summary',
    'details',
  ].any((key) => map[key] != null);
}

String _classInfo(Map<String, dynamic> json) {
  final direct = _firstString(json, const [
    'class_info',
    'classInfo',
    'class_name',
    'className',
  ]);
  if (direct != null) return direct;
  final cls = json['class'];
  if (cls is String) return cls.trim();
  if (cls is Map) {
    final map = Map<String, dynamic>.from(cls);
    return _firstString(map, const ['name', 'class_name', 'title']) ?? '';
  }
  return '';
}
