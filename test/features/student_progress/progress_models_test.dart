import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/features/student_progress/models/progress_models.dart';

void main() {
  test('teacher sheet parses criteria, null scores, and notes', () {
    final sheet = TeacherProgressSheet.fromJson({
      'date': '2026-12-21',
      'criteria': [
        {'key': 'homework', 'label': 'Homework', 'max': 10},
      ],
      'students': [
        {
          'student': {
            'id': 41,
            'name': 'Rahim',
            'class': 'Class 5',
            'roll_no': '12',
            'photo_url': null,
          },
          'scores': {'homework': 8},
          'score': 85,
          'note': 'Good work',
        },
        {
          'student': {'id': 42, 'name': 'Karim', 'roll_no': '13'},
          'scores': null,
          'score': null,
          'note': null,
        },
      ],
    });

    expect(sheet.students, hasLength(2));
    expect(sheet.students.first.score, 85);
    expect(sheet.students.last.score, isNull);
    expect(sheet.students.last.isRated, isFalse);
  });

  test('parent progress accepts envelope wrapping and null rank', () {
    final response = ParentProgressResponse.fromJson({
      'data': {
        'period': 'week',
        'from': '2026-12-20',
        'to': '2026-12-26',
        'children': [
          {
            'student': {'id': 41, 'name': 'Rahim', 'class': 'Class 5'},
            'score': 87.5,
            'days_rated': 2,
            'class_rank': null,
            'criteria': [
              {'key': 'homework', 'label': 'Homework', 'max': 10, 'score': 8.5},
            ],
            'days': [
              {'date': '2026-12-20', 'score': 85},
            ],
            'notes': [
              {
                'date': '2026-12-21',
                'teacher': 'Karim Sir',
                'note': 'Good work',
              },
            ],
          },
        ],
      },
    });

    expect(response.period, 'week');
    expect(response.children.single.score, 87.5);
    expect(response.children.single.classRank, isNull);
    expect(response.children.single.hasRating, isTrue);
  });

  test('toppers keep shared ranks', () {
    final response = ProgressToppersResponse.fromJson({
      'period': 'day',
      'from': '2026-12-21',
      'to': '2026-12-21',
      'toppers': [
        {
          'rank': 1,
          'score': 96,
          'days_rated': 1,
          'student': {'id': 41, 'name': 'Rahim', 'class': 'Class 5'},
        },
        {
          'rank': 1,
          'score': 96,
          'days_rated': 1,
          'student': {'id': 42, 'name': 'Karim', 'class': 'Class 5'},
        },
      ],
    });

    expect(response.toppers, hasLength(2));
    expect(response.toppers.every((item) => item.rank == 1), isTrue);
  });

  test('admin list parses paginated students and unrated scores', () {
    final list = AdminProgressList.fromJson({
      'period': 'day',
      'from': '2026-12-21',
      'to': '2026-12-21',
      'toppers': [],
      'students': {
        'current_page': 1,
        'last_page': 2,
        'data': [
          {
            'student': {'id': 41, 'name': 'Rahim', 'roll_no': '12'},
            'score': null,
            'rank': null,
            'days_rated': 0,
          },
        ],
      },
    });

    expect(list.students.single.score, isNull);
    expect(list.hasMore, isTrue);
  });

  test('admin list prefers paginator data over sibling lists', () {
    final list = AdminProgressList.fromJson({
      'period': 'day',
      'from': '2026-12-21',
      'to': '2026-12-21',
      'toppers': [],
      'students': {
        'current_page': 1,
        'last_page': 1,
        'links': [
          {'url': null, 'label': '1', 'active': true},
        ],
        'data': [
          {
            'student': {'id': 41, 'name': 'Rahim', 'roll_no': '12'},
            'score': 90,
            'rank': 1,
            'days_rated': 1,
          },
        ],
      },
    });

    expect(list.students.single.student.name, 'Rahim');
    expect(list.students.single.score, 90);
  });

  test('admin detail defaults period to month', () {
    final detail = AdminStudentProgressDetail.fromJson({
      'student': {'id': 41, 'name': 'Rahim'},
      'score': 80,
      'days_rated': 4,
      'class_rank': 2,
      'criteria': [],
      'days': [],
      'notes': [],
    });

    expect(detail.period, 'month');
    expect(detail.child.score, 80);
    expect(detail.child.classRank, 2);
  });
}
