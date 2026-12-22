import 'admin_daily_work.dart';
import 'admin_form_models.dart';
import 'admin_json.dart';
import 'admin_v1_models.dart';

/// Filter options returned beside a result list.
class AdminResultFilters {
  final List<AdminOption> classes;
  final List<AdminOption> exams;
  final List<AdminOption> years;
  final String? year;

  const AdminResultFilters({
    this.classes = const [],
    this.exams = const [],
    this.years = const [],
    this.year,
  });

  factory AdminResultFilters.fromPayload(dynamic payload) {
    final root = adminPayloadMap(payload);
    final filters = root['filters'] is Map
        ? AdminJson.map(root['filters'])
        : const <String, dynamic>{};
    return AdminResultFilters(
      classes: _options(root['classes']),
      exams: _options(root['exams']),
      years: _options(root['years']),
      year: AdminJson.firstString(filters, const ['year']),
    );
  }

  static List<AdminOption> _options(dynamic value) {
    if (value == null) return const [];
    return AdminOption.listFrom(
      value,
    ).where((option) => option.id.isNotEmpty).toList(growable: false);
  }
}

/// Ranked results across classes and exams, with the filter options.
class AdminResultList {
  final List<AdminResultRow> rows;
  final AdminResultFilters filters;

  const AdminResultList({required this.rows, required this.filters});
}

/// One class and exam on the result publication list.
class AdminPublishGroup {
  final String classId;
  final String examId;
  final String className;
  final String examName;
  final int? studentsCount;
  final String status;
  final bool? isPublished;
  final String? year;

  const AdminPublishGroup({
    required this.classId,
    required this.examId,
    required this.className,
    required this.examName,
    this.studentsCount,
    this.status = '',
    this.isPublished,
    this.year,
  });

  /// Item sent to `POST /admin/results/publish` with scope `class`.
  String get publishItem => '$classId|$examId';

  String get selectionKey => '$classId|$examId';

  bool get published {
    if (isPublished != null) return isPublished!;
    final value = status.trim().toLowerCase();
    return value == 'published' || value == 'public';
  }

  bool get partial {
    final value = status.trim().toLowerCase();
    return value == 'partial' || value == 'partially published';
  }

  factory AdminPublishGroup.fromJson(
    Map<String, dynamic> json, {
    String? parentClassId,
    String? parentClassName,
  }) {
    final schoolClass = _mapOf(
      json['schoolClass'] ?? json['school_class'] ?? json['class'],
    );
    final exam = _mapOf(json['exam']);
    final key = AdminJson.string(json['key']) ?? '';
    final keyParts = key.contains('|') ? key.split('|') : const <String>[];

    final classId =
        AdminJson.firstString(json, const ['class_id', 'school_class_id']) ??
        AdminJson.firstString(schoolClass, const ['id']) ??
        parentClassId ??
        (keyParts.length == 2 ? keyParts.first.trim() : '');
    final examId =
        AdminJson.firstString(json, const ['exam_id']) ??
        AdminJson.firstString(exam, const ['id']) ??
        (keyParts.length == 2 ? keyParts.last.trim() : '');

    final className =
        AdminJson.firstString(json, const ['class_name']) ??
        AdminJson.firstString(schoolClass, const ['name', 'class_name']) ??
        (json['class'] is String ? AdminJson.string(json['class']) : null) ??
        parentClassName ??
        '';
    final examName =
        AdminJson.firstString(json, const ['exam_name']) ??
        AdminJson.firstString(exam, const ['name', 'title']) ??
        (json['exam'] is String ? AdminJson.string(json['exam']) : null) ??
        '';

    final status =
        AdminJson.firstString(json, const [
          'status',
          'publish_status',
          'publication_status',
        ]) ??
        '';
    final rawPublic = AdminJson.firstValue(json, const [
      'is_public',
      'is_published',
      'published',
    ]);
    bool? isPublished;
    if (rawPublic is bool || rawPublic is num) {
      isPublished = AdminJson.boolean(rawPublic);
    } else if (rawPublic is String) {
      final value = rawPublic.trim().toLowerCase();
      if (value == 'published' || value == 'true' || value == '1') {
        isPublished = true;
      } else if (value == 'draft' ||
          value == 'unpublished' ||
          value == 'false' ||
          value == '0') {
        isPublished = false;
      }
    }
    if (isPublished == null && status.isNotEmpty) {
      final value = status.trim().toLowerCase();
      if (value == 'published') isPublished = true;
      if (value == 'draft' || value == 'unpublished') isPublished = false;
    }

    final students = json['students'];
    final studentsCount =
        AdminJson.integer(
          AdminJson.firstValue(json, const [
            'students_count',
            'student_count',
            'total_students',
            'count',
          ]),
        ) ??
        (students is List ? students.length : AdminJson.integer(students));

    return AdminPublishGroup(
      classId: classId,
      examId: examId,
      className: className,
      examName: examName,
      studentsCount: studentsCount,
      status: status,
      isPublished: isPublished,
      year: AdminJson.firstString(json, const ['year']),
    );
  }

  static Map<String, dynamic> _mapOf(dynamic value) {
    return value is Map ? AdminJson.map(value) : const {};
  }

  /// Reads publication rows, including classes that nest their exams.
  static List<AdminPublishGroup> listFromPayload(dynamic payload) {
    final rows = adminFindCollection(payload, const [
      'groups',
      'publications',
      'publish_list',
      'publish',
      'results',
      'items',
      'records',
      'rows',
      'list',
      'data',
      'classes',
    ]);
    final groups = <AdminPublishGroup>[];
    for (final row in rows) {
      final nested = row['exams'] ?? row['publications'] ?? row['results'];
      if (nested is List &&
          nested.whereType<Map>().isNotEmpty &&
          !row.containsKey('exam_id') &&
          row['exam'] is! Map) {
        final classId = AdminJson.idOf(row);
        final className =
            AdminJson.firstString(row, const ['name', 'class_name']) ?? '';
        for (final item in nested.whereType<Map>()) {
          groups.add(
            AdminPublishGroup.fromJson(
              AdminJson.map(item),
              parentClassId: classId,
              parentClassName: className,
            ),
          );
        }
        continue;
      }
      groups.add(AdminPublishGroup.fromJson(row));
    }
    return groups
        .where((group) => group.classId.isNotEmpty && group.examId.isNotEmpty)
        .toList(growable: false);
  }
}

/// Publication list with its filter options.
class AdminPublishList {
  final List<AdminPublishGroup> groups;
  final AdminResultFilters filters;

  const AdminPublishList({required this.groups, required this.filters});
}

/// A semester and the weight it contributes to the annual result.
class AdminSemesterWeight {
  final String id;
  final String name;
  final num? weight;

  const AdminSemesterWeight({
    required this.id,
    required this.name,
    this.weight,
  });

  factory AdminSemesterWeight.fromJson(Map<String, dynamic> json) {
    return AdminSemesterWeight(
      id: AdminJson.idOf(json).isNotEmpty
          ? AdminJson.idOf(json)
          : (AdminJson.firstString(json, const ['semester_id', 'name']) ?? ''),
      name:
          AdminJson.firstString(json, const [
            'name',
            'title',
            'semester_name',
            'label',
          ]) ??
          '',
      weight: AdminJson.number(json['weight'] ?? json['share']),
    );
  }
}

/// GPA, grade, and percentage shown in one semester or annual cell.
class AdminSemesterScore {
  final num? gpa;
  final String? grade;
  final num? percentage;
  final bool? provisional;

  const AdminSemesterScore({
    this.gpa,
    this.grade,
    this.percentage,
    this.provisional,
  });

  bool get isEmpty =>
      gpa == null && (grade ?? '').trim().isEmpty && percentage == null;

  factory AdminSemesterScore.fromValue(dynamic value) {
    if (value is Map) {
      final json = AdminJson.map(value);
      final rawProvisional = AdminJson.firstValue(json, const [
        'provisional',
        'is_provisional',
      ]);
      final status = (AdminJson.firstString(json, const ['status']) ?? '')
          .toLowerCase();
      final complete = json['complete'];
      return AdminSemesterScore(
        gpa: AdminJson.number(
          AdminJson.firstValue(json, const [
            'gpa',
            'average_gpa',
            'avg_gpa',
            'point',
          ]),
        ),
        grade: AdminJson.firstString(json, const [
          'grade',
          'total_grade',
          'letter_grade',
        ]),
        percentage: AdminJson.number(
          AdminJson.firstValue(json, const [
            'percentage',
            'percent',
            'percentage_marks',
            'marks_percentage',
          ]),
        ),
        provisional: rawProvisional != null
            ? AdminJson.boolean(rawProvisional)
            : complete != null
            ? !AdminJson.boolean(complete)
            : (status == 'provisional' ? true : null),
      );
    }
    if (value is num) return AdminSemesterScore(gpa: value);
    final text = AdminJson.string(value);
    if (text == null || text == '—' || text == '-') {
      return const AdminSemesterScore();
    }
    final number = num.tryParse(text);
    if (number != null) return AdminSemesterScore(gpa: number);
    return AdminSemesterScore(grade: text);
  }
}

/// One student's semester and annual results.
class AdminSemesterStudent {
  final String studentId;
  final String studentName;
  final String? rollNo;
  final Map<String, AdminSemesterScore> semesterScores;
  final List<AdminSemesterScore> orderedScores;
  final AdminSemesterScore annual;

  const AdminSemesterStudent({
    required this.studentId,
    required this.studentName,
    this.rollNo,
    this.semesterScores = const {},
    this.orderedScores = const [],
    this.annual = const AdminSemesterScore(),
  });

  AdminSemesterScore scoreFor(AdminSemesterWeight semester, int index) {
    final byId = semesterScores[semester.id];
    if (byId != null) return byId;
    final byName = semesterScores[semester.name.trim().toLowerCase()];
    if (byName != null) return byName;
    if (index < orderedScores.length) return orderedScores[index];
    return const AdminSemesterScore();
  }

  factory AdminSemesterStudent.fromJson(Map<String, dynamic> json) {
    final student = json['student'] is Map
        ? AdminJson.map(json['student'])
        : const <String, dynamic>{};
    final scores = <String, AdminSemesterScore>{};
    final ordered = <AdminSemesterScore>[];

    void addScore(String? id, String? name, dynamic value, {int? index}) {
      final score = AdminSemesterScore.fromValue(value);
      if (id != null && id.trim().isNotEmpty) scores[id.trim()] = score;
      if (name != null && name.trim().isNotEmpty) {
        scores[name.trim().toLowerCase()] = score;
      }
      if (index != null) {
        while (ordered.length <= index) {
          ordered.add(const AdminSemesterScore());
        }
        ordered[index] = score;
      } else {
        ordered.add(score);
      }
    }

    final rawSemesters =
        json['semester_results'] ??
        json['semesters'] ??
        json['semester_scores'] ??
        json['results'];
    if (rawSemesters is List) {
      for (var i = 0; i < rawSemesters.length; i++) {
        final item = rawSemesters[i];
        if (item is Map) {
          final map = AdminJson.map(item);
          final nested = map['semester'] is Map
              ? AdminJson.map(map['semester'])
              : const <String, dynamic>{};
          addScore(
            AdminJson.firstString(map, const ['semester_id']) ??
                AdminJson.firstString(nested, const ['id']),
            AdminJson.firstString(map, const ['semester_name', 'name']) ??
                AdminJson.firstString(nested, const ['name']),
            map,
            index: i,
          );
        } else {
          addScore(null, null, item, index: i);
        }
      }
    } else if (rawSemesters is Map) {
      var index = 0;
      AdminJson.map(rawSemesters).forEach((key, value) {
        final map = value is Map ? AdminJson.map(value) : null;
        addScore(
          map == null
              ? key
              : (AdminJson.firstString(map, const ['semester_id', 'id']) ??
                    key),
          map == null
              ? key
              : (AdminJson.firstString(map, const ['semester_name', 'name']) ??
                    key),
          value,
          index: index,
        );
        index++;
      });
    }

    // Columns stored directly on the student, such as `semester_1`.
    json.forEach((key, value) {
      final match = RegExp(
        r'^(?:semester|sem)_?(\d+)$',
        caseSensitive: false,
      ).firstMatch(key);
      if (match == null || value == null) return;
      final index = (int.tryParse(match.group(1)!) ?? 1) - 1;
      addScore(key, null, value, index: index < 0 ? 0 : index);
    });

    var annualValue =
        json['annual'] ?? json['annual_result'] ?? json['annual_results'];
    AdminSemesterScore annual;
    if (annualValue is Map || annualValue is num) {
      annual = AdminSemesterScore.fromValue(annualValue);
    } else {
      annual = AdminSemesterScore(
        gpa: AdminJson.number(
          AdminJson.firstValue(json, const [
            'annual_gpa',
            'annual_average_gpa',
          ]),
        ),
        grade: AdminJson.firstString(json, const ['annual_grade']),
        percentage: AdminJson.number(
          AdminJson.firstValue(json, const [
            'annual_percentage',
            'annual_percent',
          ]),
        ),
      );
    }
    final topProvisional = AdminJson.firstValue(json, const [
      'provisional',
      'is_provisional',
      'annual_provisional',
    ]);
    if (topProvisional != null && annual.provisional == null) {
      annual = AdminSemesterScore(
        gpa: annual.gpa,
        grade: annual.grade,
        percentage: annual.percentage,
        provisional: AdminJson.boolean(topProvisional),
      );
    }

    return AdminSemesterStudent(
      studentId:
          AdminJson.firstString(json, const ['student_id']) ??
          AdminJson.firstString(student, const ['id', 'student_id']) ??
          AdminJson.firstString(json, const ['id']) ??
          '',
      studentName:
          AdminJson.firstString(json, const ['student_name', 'name']) ??
          AdminJson.firstString(student, const ['name', 'student_name']) ??
          '',
      rollNo:
          AdminJson.firstString(json, const ['roll_no', 'roll']) ??
          AdminJson.firstString(student, const ['roll_no', 'roll']),
      semesterScores: scores,
      orderedScores: ordered,
      annual: annual,
    );
  }
}

/// Semester and annual results of a class.
class AdminSemesterResults {
  final List<AdminSemesterWeight> semesters;
  final List<AdminSemesterStudent> students;
  final AdminResultFilters filters;

  const AdminSemesterResults({
    required this.semesters,
    required this.students,
    required this.filters,
  });

  factory AdminSemesterResults.fromPayload(dynamic payload) {
    final root = adminPayloadMap(payload);
    final semesterRows = <Map<String, dynamic>>[];
    final rawSemesters = root['semesters'] ?? root['semester_list'];
    if (rawSemesters is List) {
      semesterRows.addAll(rawSemesters.whereType<Map>().map(AdminJson.map));
    } else if (rawSemesters is Map) {
      AdminJson.map(rawSemesters).forEach((key, value) {
        if (value is Map) {
          final map = AdminJson.map(value);
          semesterRows.add({if (!map.containsKey('id')) 'id': key, ...map});
        }
      });
    }

    final weights = root['weights'] ?? root['annual_weights'];
    final students =
        adminFindCollection(payload, const [
              'students',
              'results',
              'rows',
              'items',
              'records',
            ])
            .map(AdminSemesterStudent.fromJson)
            .where(
              (student) =>
                  student.studentName.isNotEmpty ||
                  student.studentId.isNotEmpty,
            )
            .toList(growable: false);

    var semesters = semesterRows
        .map(AdminSemesterWeight.fromJson)
        .where((semester) => semester.name.isNotEmpty || semester.id.isNotEmpty)
        .toList();

    if (weights is Map && semesters.isNotEmpty) {
      final weightMap = AdminJson.map(weights);
      semesters = [
        for (final semester in semesters)
          AdminSemesterWeight(
            id: semester.id,
            name: semester.name,
            weight:
                semester.weight ??
                AdminJson.number(
                  weightMap[semester.id] ?? weightMap[semester.name],
                ),
          ),
      ];
    }

    if (semesters.isEmpty) {
      final count = students.fold<int>(
        0,
        (max, student) => student.orderedScores.length > max
            ? student.orderedScores.length
            : max,
      );
      semesters = [
        for (var i = 0; i < count; i++)
          AdminSemesterWeight(id: '${i + 1}', name: ''),
      ];
    }

    return AdminSemesterResults(
      semesters: semesters,
      students: students,
      filters: AdminResultFilters.fromPayload(payload),
    );
  }
}
