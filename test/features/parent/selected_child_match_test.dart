import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/features/auth/data/models/parent_models.dart';
import 'package:pathshala_bondhu/shared/utils/selected_child.dart';

StudentInfo _child({
  required int id,
  required String studentId,
  required String userId,
}) {
  return StudentInfo(
    id: id,
    schoolId: '1',
    userId: userId,
    parentId: '3',
    studentId: studentId,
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
  );
}

void main() {
  final nila = _child(id: 1, studentId: 'ST-1', userId: '11');
  final rafi = _child(id: 2, studentId: 'ST-2', userId: '12');

  test('selected child records match public, database, and user ids', () {
    expect(recordMatchesStudent('ST-2', rafi), isTrue);
    expect(recordMatchesStudent('2', rafi), isTrue);
    expect(recordMatchesStudent('12', rafi), isTrue);
    expect(recordMatchesStudent('ST-1', rafi), isFalse);

    final records = [
      {'id': '1', 'rate': '95%'},
      {'id': '2', 'rate': '50%'},
    ];
    final selected = recordsForSelectedChild(
      records: records,
      selected: rafi,
      studentIdOf: (item) => item['id']!,
    );
    expect(selected, hasLength(1));
    expect(selected.first['rate'], '50%');

    final publicIds = [
      {'id': 'ST-1', 'rate': '95%'},
      {'id': 'ST-2', 'rate': '50%'},
    ];
    final exact = recordsForSelectedChild(
      records: publicIds,
      selected: nila,
      studentIdOf: (item) => item['id']!,
    );
    expect(exact.single['rate'], '95%');
  });
}
