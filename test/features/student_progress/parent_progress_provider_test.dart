import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/features/auth/data/models/parent_models.dart';
import 'package:pathshala_bondhu/features/student_progress/data/progress_service.dart';
import 'package:pathshala_bondhu/features/student_progress/models/progress_models.dart';
import 'package:pathshala_bondhu/features/student_progress/provider/parent_progress_provider.dart';

class _FakeProgressService extends ProgressService {
  @override
  Future<ParentProgressResponse> getParentProgress({
    String period = 'day',
    String? date,
    int? studentId,
  }) async {
    final score = period == 'week' ? 70 : 88;
    return ParentProgressResponse(
      period: period,
      from: date ?? '',
      to: date ?? '',
      children: [
        ParentProgressChild(
          student: const ProgressStudent(id: 41, name: 'Nila Rahman'),
          score: score,
          daysRated: 1,
        ),
      ],
    );
  }

  @override
  Future<ProgressToppersResponse> getToppers({
    String? period,
    String? date,
    int? classId,
  }) async {
    return const ProgressToppersResponse(
      period: 'day',
      from: '',
      to: '',
      toppers: [],
    );
  }
}

StudentInfo _child() {
  return StudentInfo(
    id: 41,
    schoolId: '1',
    userId: '2',
    parentId: '3',
    studentId: 'ST-1',
    classId: '4',
    academicSessionId: '5',
    rollNo: '12',
    createdAt: '2026-01-01',
    updatedAt: '2026-01-01',
    classInfo: ClassInfo(
      id: 4,
      schoolId: '1',
      name: 'Class 5',
      numericValue: '5',
      createdAt: '2026-01-01',
      updatedAt: '2026-01-01',
    ),
    academicSession: AcademicSession(
      id: 5,
      schoolId: '1',
      title: '2026',
      isCurrent: '1',
      createdAt: '2026-01-01',
      updatedAt: '2026-01-01',
    ),
    user: StudentUser(
      id: 2,
      schoolId: '1',
      name: 'Nila Rahman',
      email: 'nila@example.com',
    ),
  );
}

void main() {
  test('details filter does not replace the home today rating', () async {
    final provider = ParentProgressProvider(service: _FakeProgressService());
    final student = _child();

    await provider.fetchHome(student: student);
    await provider.fetch(student: student, period: 'week');

    expect(provider.homeChildFor(student)?.score, 88);
    expect(provider.childFor(student)?.score, 70);
    expect(provider.period, 'week');
  });
}
