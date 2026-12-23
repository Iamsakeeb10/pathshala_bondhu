import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/features/results/data/models/result_models.dart';

void main() {
  final examSubjects = [
    {'subject': 'Bangla', 'marks': '80.00', 'grade': 'A+', 'gpa': '5.00'},
    {'subject': 'English', 'marks': '80.00', 'grade': 'A+', 'gpa': '5.00'},
    {'subject': 'Mathematics', 'marks': '80.00', 'grade': 'A+', 'gpa': '5.00'},
    {
      'subject': 'Information & Communication Technology',
      'marks': '50.00',
      'grade': 'A+',
      'gpa': '5.00',
    },
    {
      'subject': 'Religion & Moral Education',
      'marks': '80.00',
      'grade': 'A+',
      'gpa': '5.00',
    },
    {
      'subject': 'Social Science',
      'marks': '80.00',
      'grade': 'A+',
      'gpa': '5.00',
    },
  ];
  final semesterSubjects = [
    {
      'subject': 'Bangla',
      'marks': 80,
      'full_marks': 100,
      'grade': 'A+',
      'gpa': '5.00',
    },
    {
      'subject': 'English',
      'marks': 80,
      'full_marks': 100,
      'grade': 'A+',
      'gpa': '5.00',
    },
    {
      'subject': 'Mathematics',
      'marks': 80,
      'full_marks': 100,
      'grade': 'A+',
      'gpa': '5.00',
    },
    {
      'subject': 'Information & Communication Technology',
      'marks': 50,
      'full_marks': 50,
      'grade': 'A+',
      'gpa': '5.00',
    },
    {
      'subject': 'Religion & Moral Education',
      'marks': 80,
      'full_marks': 100,
      'grade': 'A+',
      'gpa': '5.00',
    },
    {
      'subject': 'Social Science',
      'marks': 80,
      'full_marks': 100,
      'grade': 'A+',
      'gpa': '5.00',
    },
  ];
  final exam = {
    'exam_name': 'বার্ষিক পরীক্ষা',
    'total_marks': 450,
    'average_gpa': 5,
    'grade': 'A+',
    'status': 'Passed',
    'subjects': examSubjects,
  };

  test('repeated semester and annual blocks are hidden', () {
    final child = ChildResult.fromJson({
      'student_name': 'Dummy Student',
      'student_id': 61020264,
      'class_info': 'Class Five (Roll: 55)',
      'academic_session': 2026,
      'exams': [exam],
      'semester_results': {
        'semesters': [
          {
            'name': '2nd Semester',
            'weight': 60,
            'total_marks': 450,
            'percentage': 81.82,
            'gpa': 5,
            'grade': 'A+',
            'status': 'Passed',
            'subjects': semesterSubjects,
          },
        ],
        'annual': {
          'total_marks': 450,
          'gpa': 5,
          'grade': 'A+',
          'status': 'Passed',
          'subjects': semesterSubjects,
        },
      },
    });

    expect(child.exams.single.examName, 'বার্ষিক পরীক্ষা');
    expect(child.semesterResults.single.name, '2nd Semester');
    expect(child.annualResults, isNotEmpty);
    expect(uniqueSemesterResults(child), isEmpty);
    expect(uniqueAnnualResults(child, uniqueSemesterResults(child)), isEmpty);
  });

  test('distinct semester subjects stay visible', () {
    final child = ChildResult.fromJson({
      'student_name': 'Shakib Ahmed',
      'student_id': '36991968',
      'class_info': 'Class Four',
      'academic_session': '2026',
      'exams': [exam],
      'semester_results': {
        'semesters': [
          {
            'name': '1st Semester',
            'total_marks': 400,
            'gpa': 4.2,
            'subjects': [
              {
                'subject': 'Bangla',
                'marks': '70.00',
                'grade': 'A-',
                'gpa': '3.50',
              },
            ],
          },
        ],
        'annual': {
          'name': 'Annual Result',
          'total_marks': 430,
          'gpa': 4.6,
          'subjects': [
            {
              'subject': 'Bangla',
              'marks': '76.00',
              'grade': 'A',
              'gpa': '4.00',
            },
          ],
        },
      },
    });

    expect(uniqueSemesterResults(child).single.name, '1st Semester');
    expect(
      uniqueAnnualResults(child, uniqueSemesterResults(child)).single.name,
      'Annual Result',
    );
  });
}
