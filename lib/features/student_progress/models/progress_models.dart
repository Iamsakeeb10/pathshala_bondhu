import '../../admin/models/admin_json.dart';

/// Shared student identity used by progress payloads.
class ProgressStudent {
  final int id;
  final String name;
  final String? className;
  final String? classId;
  final String? rollNo;
  final String? photoUrl;

  const ProgressStudent({
    required this.id,
    required this.name,
    this.className,
    this.classId,
    this.rollNo,
    this.photoUrl,
  });

  factory ProgressStudent.fromJson(Map<String, dynamic> json) {
    final nested = json['student'] is Map
        ? AdminJson.map(json['student'])
        : json;
    final classValue = nested['class'];
    String? className;
    String? classId = AdminJson.firstString(nested, const ['class_id']);
    if (classValue is Map) {
      final classMap = AdminJson.map(classValue);
      className = AdminJson.firstString(classMap, const ['name', 'title']);
      classId ??= AdminJson.firstString(classMap, const ['id']);
    } else {
      className = AdminJson.string(classValue);
    }
    return ProgressStudent(
      id: AdminJson.integer(nested['id']) ?? 0,
      name: AdminJson.firstString(nested, const ['name', 'student_name']) ?? '',
      className: className,
      classId: classId,
      rollNo: AdminJson.firstString(nested, const ['roll_no', 'roll']),
      photoUrl: AdminJson.firstString(nested, const [
        'photo_url',
        'avatar',
        'avatar_url',
      ]),
    );
  }
}

/// One rating criterion, optionally with a period score.
class ProgressCriterion {
  final String key;
  final String label;
  final num max;
  final num? score;

  const ProgressCriterion({
    required this.key,
    required this.label,
    this.max = 10,
    this.score,
  });

  factory ProgressCriterion.fromJson(Map<String, dynamic> json) {
    return ProgressCriterion(
      key: AdminJson.firstString(json, const ['key', 'id']) ?? '',
      label: AdminJson.firstString(json, const ['label', 'name']) ?? '',
      max: AdminJson.number(json['max']) ?? 10,
      score: AdminJson.number(json['score']),
    );
  }
}

/// One day's score for the progress chart.
class ProgressDayScore {
  final String date;
  final num? score;

  const ProgressDayScore({required this.date, this.score});

  factory ProgressDayScore.fromJson(Map<String, dynamic> json) {
    return ProgressDayScore(
      date: AdminJson.firstString(json, const ['date']) ?? '',
      score: AdminJson.number(json['score']),
    );
  }
}

/// A teacher note shown to the parent or admin.
class ProgressNote {
  final String date;
  final String? teacher;
  final String note;

  const ProgressNote({required this.date, this.teacher, required this.note});

  factory ProgressNote.fromJson(Map<String, dynamic> json) {
    return ProgressNote(
      date: AdminJson.firstString(json, const ['date']) ?? '',
      teacher: AdminJson.firstString(json, const ['teacher', 'teacher_name']),
      note: AdminJson.firstString(json, const ['note', 'text']) ?? '',
    );
  }
}

/// One ranked student on the toppers list.
class ProgressTopper {
  final int rank;
  final num score;
  final int daysRated;
  final ProgressStudent student;

  const ProgressTopper({
    required this.rank,
    required this.score,
    required this.daysRated,
    required this.student,
  });

  factory ProgressTopper.fromJson(Map<String, dynamic> json) {
    return ProgressTopper(
      rank: AdminJson.integer(json['rank']) ?? 0,
      score: AdminJson.number(json['score']) ?? 0,
      daysRated: AdminJson.integer(json['days_rated']) ?? 0,
      student: ProgressStudent.fromJson(json),
    );
  }
}

/// Teacher rating sheet for one class and date.
class TeacherProgressSheet {
  final String date;
  final List<ProgressCriterion> criteria;
  final List<TeacherProgressRow> students;

  const TeacherProgressSheet({
    required this.date,
    required this.criteria,
    required this.students,
  });

  factory TeacherProgressSheet.fromJson(dynamic payload) {
    final root = _rootMap(payload);
    return TeacherProgressSheet(
      date: AdminJson.firstString(root, const ['date']) ?? '',
      criteria: _criteria(root['criteria']),
      students: _maps(
        root['students'],
      ).map(TeacherProgressRow.fromJson).toList(growable: false),
    );
  }
}

/// One student row on the teacher rating sheet.
class TeacherProgressRow {
  final ProgressStudent student;
  final Map<String, num> scores;
  final num? score;
  final String? note;

  const TeacherProgressRow({
    required this.student,
    this.scores = const {},
    this.score,
    this.note,
  });

  bool get isRated => scores.isNotEmpty;

  factory TeacherProgressRow.fromJson(Map<String, dynamic> json) {
    return TeacherProgressRow(
      student: ProgressStudent.fromJson(json),
      scores: _scoreMap(json['scores']),
      score: AdminJson.number(json['score']),
      note: AdminJson.firstString(json, const ['note']),
    );
  }
}

/// Parent progress for one child in a period.
class ParentProgressChild {
  final ProgressStudent student;
  final num? score;
  final int daysRated;
  final int? classRank;
  final List<ProgressCriterion> criteria;
  final List<ProgressDayScore> days;
  final List<ProgressNote> notes;

  const ParentProgressChild({
    required this.student,
    this.score,
    this.daysRated = 0,
    this.classRank,
    this.criteria = const [],
    this.days = const [],
    this.notes = const [],
  });

  bool get hasRating => score != null || daysRated > 0;

  factory ParentProgressChild.fromJson(Map<String, dynamic> json) {
    return ParentProgressChild(
      student: ProgressStudent.fromJson(json),
      score: AdminJson.number(json['score']),
      daysRated: AdminJson.integer(json['days_rated']) ?? 0,
      classRank: AdminJson.integer(json['class_rank'] ?? json['rank']),
      criteria: _criteria(json['criteria']),
      days: _maps(
        json['days'],
      ).map(ProgressDayScore.fromJson).toList(growable: false),
      notes: _maps(
        json['notes'],
      ).map(ProgressNote.fromJson).toList(growable: false),
    );
  }
}

/// Parent progress response for one or more children.
class ParentProgressResponse {
  final String period;
  final String from;
  final String to;
  final List<ParentProgressChild> children;

  const ParentProgressResponse({
    required this.period,
    required this.from,
    required this.to,
    required this.children,
  });

  factory ParentProgressResponse.fromJson(dynamic payload) {
    final root = _rootMap(payload);
    final children = _maps(
      root['children'] ?? root['students'] ?? root['data'],
    ).map(ParentProgressChild.fromJson).toList(growable: false);
    return ParentProgressResponse(
      period: AdminJson.firstString(root, const ['period']) ?? 'day',
      from: AdminJson.firstString(root, const ['from']) ?? '',
      to: AdminJson.firstString(root, const ['to']) ?? '',
      children: children,
    );
  }
}

/// Shared toppers response.
class ProgressToppersResponse {
  final String period;
  final String from;
  final String to;
  final List<ProgressTopper> toppers;

  const ProgressToppersResponse({
    required this.period,
    required this.from,
    required this.to,
    required this.toppers,
  });

  factory ProgressToppersResponse.fromJson(dynamic payload) {
    final root = _rootMap(payload);
    return ProgressToppersResponse(
      period: AdminJson.firstString(root, const ['period']) ?? 'day',
      from: AdminJson.firstString(root, const ['from']) ?? '',
      to: AdminJson.firstString(root, const ['to']) ?? '',
      toppers: _maps(
        root['toppers'],
      ).map(ProgressTopper.fromJson).toList(growable: false),
    );
  }
}

/// One student on the admin progress list.
class AdminProgressStudent {
  final ProgressStudent student;
  final num? score;
  final int? rank;
  final int daysRated;

  const AdminProgressStudent({
    required this.student,
    this.score,
    this.rank,
    this.daysRated = 0,
  });

  factory AdminProgressStudent.fromJson(Map<String, dynamic> json) {
    return AdminProgressStudent(
      student: ProgressStudent.fromJson(json),
      score: AdminJson.number(json['score']),
      rank: AdminJson.integer(json['rank'] ?? json['class_rank']),
      daysRated: AdminJson.integer(json['days_rated']) ?? 0,
    );
  }
}

/// Admin progress list with toppers and pagination.
class AdminProgressList {
  final String period;
  final String from;
  final String to;
  final List<ProgressTopper> toppers;
  final List<AdminProgressStudent> students;
  final bool hasMore;
  final int page;

  const AdminProgressList({
    required this.period,
    required this.from,
    required this.to,
    required this.toppers,
    required this.students,
    this.hasMore = false,
    this.page = 1,
  });

  factory AdminProgressList.fromJson(dynamic payload, {int page = 1}) {
    final root = _rootMap(payload);
    final studentsSource = root['students'] ?? root['data'] ?? root['items'];
    return AdminProgressList(
      period: AdminJson.firstString(root, const ['period']) ?? 'day',
      from: AdminJson.firstString(root, const ['from']) ?? '',
      to: AdminJson.firstString(root, const ['to']) ?? '',
      toppers: _maps(
        root['toppers'],
      ).map(ProgressTopper.fromJson).toList(growable: false),
      students: _maps(
        studentsSource,
      ).map(AdminProgressStudent.fromJson).toList(growable: false),
      hasMore: AdminJson.hasNextPage(root, requestedPage: page),
      page: page,
    );
  }
}

/// Admin detail for one student. Same shape as a parent child payload.
class AdminStudentProgressDetail {
  final String period;
  final String from;
  final String to;
  final ParentProgressChild child;

  const AdminStudentProgressDetail({
    required this.period,
    required this.from,
    required this.to,
    required this.child,
  });

  factory AdminStudentProgressDetail.fromJson(dynamic payload) {
    final root = _rootMap(payload);
    final nested = root['student'] is Map && root['score'] == null
        ? root
        : root;
    final childSource = nested['progress'] is Map
        ? {...AdminJson.map(nested['progress']), ...nested}
        : nested;
    return AdminStudentProgressDetail(
      period: AdminJson.firstString(root, const ['period']) ?? 'month',
      from: AdminJson.firstString(root, const ['from']) ?? '',
      to: AdminJson.firstString(root, const ['to']) ?? '',
      child: ParentProgressChild.fromJson(childSource),
    );
  }
}

Map<String, dynamic> _rootMap(dynamic payload) {
  if (payload is List) {
    return {'data': payload};
  }
  if (payload is Map) {
    final root = AdminJson.map(payload);
    if (root['data'] is Map) {
      return {...root, ...AdminJson.map(root['data'])};
    }
    return root;
  }
  return const {};
}

List<Map<String, dynamic>> _maps(dynamic value) {
  if (value is Map) {
    final map = AdminJson.map(value);
    if (map['data'] is List) {
      return AdminJson.mapList(map['data']);
    }
  }
  return AdminJson.mapList(value);
}

List<ProgressCriterion> _criteria(dynamic value) {
  return _maps(value).map(ProgressCriterion.fromJson).toList(growable: false);
}

Map<String, num> _scoreMap(dynamic value) {
  if (value is! Map) return const {};
  final scores = <String, num>{};
  value.forEach((key, item) {
    final parsed = AdminJson.number(item);
    if (parsed == null) return;
    scores[key.toString()] = parsed;
  });
  return scores;
}
