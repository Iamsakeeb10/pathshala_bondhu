import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/features/auth/data/models/parent_models.dart';
import 'package:pathshala_bondhu/features/auth/data/services/auth_service.dart';
import 'package:pathshala_bondhu/features/students/provider/student_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthService extends AuthService {
  _FakeAuthService(this.children, {this.delay = Duration.zero});

  final List<StudentInfo> children;
  final Duration delay;

  @override
  Future<GetStudentsResponse> getParentStudents() async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    return GetStudentsResponse(students: children);
  }
}

StudentInfo _child({
  required int id,
  required String studentId,
  required String name,
}) {
  return StudentInfo(
    id: id,
    schoolId: '1',
    userId: '$id',
    parentId: '3',
    studentId: studentId,
    classId: '4',
    academicSessionId: '5',
    rollNo: '$id',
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
      id: id,
      schoolId: '1',
      name: name,
      email: '$studentId@example.com',
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final children = [
    _child(id: 1, studentId: 'ST-1', name: 'Nila Rahman'),
    _child(id: 2, studentId: 'ST-2', name: 'Rafi Rahman'),
  ];

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('selectStudent updates the active child', () async {
    final provider = StudentProvider(authService: _FakeAuthService(children));
    await provider.fetchStudents();
    expect(provider.selectedStudent?.studentId, 'ST-1');

    await provider.selectStudent(children.last);
    expect(provider.selectedStudent?.studentId, 'ST-2');
  });

  test('refetch keeps a child chosen while students reload', () async {
    SharedPreferences.setMockInitialValues({'selected_student_id': 'ST-1'});
    final provider = StudentProvider(
      authService: _FakeAuthService(
        children,
        delay: const Duration(milliseconds: 40),
      ),
    );

    final firstLoad = provider.fetchStudents();
    await firstLoad;
    expect(provider.selectedStudent?.studentId, 'ST-1');

    final reload = provider.fetchStudents();
    await provider.selectStudent(children.last);
    await reload;

    expect(provider.selectedStudent?.studentId, 'ST-2');
  });
}
