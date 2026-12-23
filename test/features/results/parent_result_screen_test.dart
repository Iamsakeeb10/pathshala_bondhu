import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/app/theme/app_theme.dart';
import 'package:pathshala_bondhu/features/auth/data/models/parent_models.dart';
import 'package:pathshala_bondhu/features/results/data/models/result_models.dart';
import 'package:pathshala_bondhu/features/results/provider/result_provider.dart';
import 'package:pathshala_bondhu/features/results/ui/result_screen.dart';
import 'package:pathshala_bondhu/features/students/provider/student_provider.dart';
import 'package:pathshala_bondhu/shared/localization/app_localizations.dart';
import 'package:provider/provider.dart';

class _SeededStudentProvider extends StudentProvider {
  _SeededStudentProvider(this._student);

  final StudentInfo _student;

  @override
  List<StudentInfo> get students => [_student];

  @override
  StudentInfo? get selectedStudent => _student;

  @override
  bool get isLoading => false;

  @override
  bool get hasMultipleStudents => false;

  @override
  bool get hasSingleStudent => true;

  @override
  bool get hasNoStudents => false;

  @override
  Future<void> fetchStudents() async {}
}

class _SeededResultProvider extends ResultProvider {
  _SeededResultProvider(this.response);

  final ResultResponse response;

  @override
  ResultResponse? get resultResponse => response;

  @override
  bool get hasResults => true;

  @override
  bool get isLoading => false;

  @override
  Future<void> fetchResults() async {}
}

void main() {
  testWidgets('repeated semester and annual blocks stay hidden', (
    tester,
  ) async {
    final subjects = [
      SubjectResult(subject: 'Bangla', marks: '80', grade: 'A+', gpa: '5.00'),
      SubjectResult(subject: 'English', marks: '80', grade: 'A+', gpa: '5.00'),
    ];
    final response = ResultResponse(
      parentName: 'Test Parent Account',
      schoolName: 'Demo School',
      totalStudents: 1,
      childrenResults: [
        ChildResult(
          studentName: 'Dummy Student',
          studentId: '61020264',
          classInfo: 'Class Five (Roll: 55)',
          academicSession: '2026',
          exams: [
            ExamResult(
              examName: 'বার্ষিক পরীক্ষা',
              totalMarks: 450,
              averageGpa: 5,
              status: 'Passed',
              subjects: subjects,
            ),
          ],
          semesterResults: [
            SemesterResult(
              name: '2nd Semester',
              totalMarks: 450,
              averageGpa: 5,
              status: 'Passed',
              subjects: subjects,
            ),
          ],
          annualResults: [
            SemesterResult(
              name: '',
              totalMarks: 450,
              averageGpa: 5,
              status: 'Passed',
              subjects: subjects,
            ),
          ],
        ),
      ],
    );
    final student = StudentInfo(
      id: 1,
      schoolId: '1',
      userId: '1',
      parentId: '3',
      studentId: '61020264',
      classId: '4',
      academicSessionId: '5',
      rollNo: '55',
      createdAt: '2026-01-01',
      updatedAt: '2026-01-01',
      classInfo: ClassInfo(
        id: 4,
        schoolId: '1',
        name: 'Class Five',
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
        id: 1,
        schoolId: '1',
        name: 'Dummy Student',
        email: 'dummy@example.com',
      ),
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, child) => MultiProvider(
          providers: [
            ChangeNotifierProvider<StudentProvider>(
              create: (_) => _SeededStudentProvider(student),
            ),
            ChangeNotifierProvider<ResultProvider>(
              create: (_) => _SeededResultProvider(response),
            ),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            theme: AppTheme.lightTheme(const Locale('en')),
            home: const ResultScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('বার্ষিক পরীক্ষা'), findsOneWidget);
    expect(find.text('Bangla'), findsOneWidget);
    expect(find.text('Semester Results'), findsNothing);
    expect(find.text('2nd Semester'), findsNothing);
    expect(find.text('Annual Result'), findsNothing);
  });
}
