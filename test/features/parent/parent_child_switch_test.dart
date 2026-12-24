import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/app/theme/app_theme.dart';
import 'package:pathshala_bondhu/app/theme/providers/auth_provider.dart';
import 'package:pathshala_bondhu/features/attendance/data/models/attendance_models.dart';
import 'package:pathshala_bondhu/features/attendance/provider/attendance_provider.dart';
import 'package:pathshala_bondhu/features/attendance/ui/attendance_screen.dart';
import 'package:pathshala_bondhu/features/auth/data/models/parent_models.dart';
import 'package:pathshala_bondhu/features/diary/data/models/parent_diary_model.dart';
import 'package:pathshala_bondhu/features/diary/provider/parent_diary_provider.dart';
import 'package:pathshala_bondhu/features/fees/data/models/fees_models.dart';
import 'package:pathshala_bondhu/features/fees/provider/fees_provider.dart';
import 'package:pathshala_bondhu/features/home/presentation/screens/home_screen.dart';
import 'package:pathshala_bondhu/features/notifications/providers/notification_provider.dart';
import 'package:pathshala_bondhu/features/profile/providers/profile_provider.dart';
import 'package:pathshala_bondhu/features/results/data/models/result_models.dart';
import 'package:pathshala_bondhu/features/results/provider/result_provider.dart';
import 'package:pathshala_bondhu/features/student_progress/provider/parent_progress_provider.dart';
import 'package:pathshala_bondhu/features/students/provider/student_provider.dart';
import 'package:pathshala_bondhu/features/teachers/provider/teachers_provider.dart';
import 'package:pathshala_bondhu/shared/localization/app_localizations.dart';
import 'package:pathshala_bondhu/shared/widgets/child_chip.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SwitchableStudentProvider extends StudentProvider {
  _SwitchableStudentProvider(this._children) : _selected = _children.first;

  final List<StudentInfo> _children;
  StudentInfo? _selected;

  @override
  List<StudentInfo> get students => _children;

  @override
  StudentInfo? get selectedStudent => _selected;

  @override
  bool get isLoading => false;

  @override
  bool get hasMultipleStudents => _children.length > 1;

  @override
  bool get hasSingleStudent => _children.length == 1;

  @override
  bool get hasNoStudents => _children.isEmpty;

  @override
  Future<void> fetchStudents() async {}

  @override
  Future<void> selectStudent(StudentInfo student) async {
    _selected = student;
    notifyListeners();
  }
}

class _SeededAttendanceProvider extends AttendanceProvider {
  _SeededAttendanceProvider(this.response);

  final AttendanceResponse response;

  @override
  AttendanceResponse? get data => response;

  @override
  bool get hasData => true;

  @override
  bool get isLoading => false;

  @override
  bool get isEmpty => false;

  @override
  Future<void> fetchAttendance() async {}
}

class _SeededFeesProvider extends FeesProvider {
  _SeededFeesProvider(this.response);

  final FeesResponse response;

  @override
  FeesResponse? get data => response;

  @override
  bool get hasData => true;

  @override
  bool get isLoading => false;

  @override
  bool get isEmpty => false;

  @override
  Future<void> fetchFees() async {}
}

class _SeededResultProvider extends ResultProvider {
  _SeededResultProvider(this.response);

  final ResultResponse response;

  @override
  ResultResponse? get resultResponse => response;

  @override
  bool get isLoading => false;

  @override
  bool get hasResults => response.childrenResults.isNotEmpty;

  @override
  Future<void> fetchResults() async {}
}

class _SeededDiaryProvider extends ParentDiaryProvider {
  _SeededDiaryProvider(this.response);

  final ParentDiaryResponse response;
  String? _id;

  @override
  ParentDiaryResponse? get diaryResponse => response;

  @override
  bool get isLoading => false;

  @override
  String? get selectedStudentId => _id;

  @override
  List<ParentDiaryEntry> get currentStudentDiaries {
    if (_id == null) return [];
    for (final child in response.childrenDiaries) {
      if (child.studentId == _id) return child.diaries;
    }
    return [];
  }

  @override
  void setSelectedStudent(String studentId) {
    _id = studentId;
    notifyListeners();
  }

  @override
  void setSelectedChild(StudentInfo student) {
    setSelectedStudent(student.studentId);
  }

  @override
  Future<void> fetchDiaries() async {}
}

StudentInfo _child({
  required int id,
  required String studentId,
  required String name,
  required String rollNo,
}) {
  return StudentInfo(
    id: id,
    schoolId: '1',
    userId: '$id',
    parentId: '3',
    studentId: studentId,
    classId: '4',
    academicSessionId: '5',
    rollNo: rollNo,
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

AttendanceResponse _attendance() {
  return AttendanceResponse(
    parentName: 'Rahima Begum',
    schoolName: 'Demo School',
    totalStudents: 2,
    monthName: 'December',
    year: 2026,
    childrenAttendance: [
      ChildAttendance(
        studentName: 'Nila Rahman',
        studentId: 'ST-1',
        classInfo: 'Class 5',
        summary: AttendanceSummary(
          totalRecords: 20,
          present: 19,
          absent: 1,
          late: 0,
          attendanceRate: '95%',
        ),
        attendanceLog: [
          AttendanceLog(date: '2026-12-01', status: 'present', remarks: ''),
        ],
      ),
      ChildAttendance(
        studentName: 'Rafi Rahman',
        studentId: 'ST-2',
        classInfo: 'Class 5',
        summary: AttendanceSummary(
          totalRecords: 20,
          present: 10,
          absent: 10,
          late: 0,
          attendanceRate: '50%',
        ),
        attendanceLog: [
          AttendanceLog(date: '2026-12-02', status: 'absent', remarks: ''),
        ],
      ),
    ],
  );
}

FeesResponse _fees() {
  return FeesResponse(
    parentName: 'Rahima Begum',
    schoolName: 'Demo School',
    totalStudents: 2,
    academicYear: 2026,
    childrenFees: [
      ChildFees(
        studentName: 'Nila Rahman',
        studentId: 'ST-1',
        classInfo: 'Class 5',
        totalPaidYear: 500,
        monthlyBreakdown: [
          MonthlyFee(monthName: 'January', paidAmount: 500, status: 'Paid'),
        ],
      ),
      ChildFees(
        studentName: 'Rafi Rahman',
        studentId: 'ST-2',
        classInfo: 'Class 5',
        totalPaidYear: 0,
        monthlyBreakdown: [
          MonthlyFee(monthName: 'January', paidAmount: 0, status: 'Unpaid'),
          MonthlyFee(monthName: 'February', paidAmount: 0, status: 'Unpaid'),
        ],
      ),
    ],
  );
}

ResultResponse _results() {
  return ResultResponse(
    parentName: 'Rahima Begum',
    schoolName: 'Demo School',
    totalStudents: 2,
    childrenResults: [
      ChildResult(
        studentName: 'Nila Rahman',
        studentId: 'ST-1',
        classInfo: 'Class 5',
        academicSession: '2026',
        exams: [
          ExamResult(
            examName: 'Half Yearly',
            totalMarks: 100,
            averageGpa: 5,
            status: 'Passed',
            subjects: const [],
          ),
        ],
      ),
      ChildResult(
        studentName: 'Rafi Rahman',
        studentId: 'ST-2',
        classInfo: 'Class 5',
        academicSession: '2026',
        exams: [
          ExamResult(
            examName: 'Annual',
            totalMarks: 100,
            averageGpa: 3.5,
            status: 'Passed',
            subjects: const [],
          ),
        ],
      ),
    ],
  );
}

ParentDiaryResponse _diaries() {
  return ParentDiaryResponse(
    parentName: 'Rahima Begum',
    schoolName: 'Demo School',
    totalStudents: 2,
    childrenDiaries: [
      ParentChildDiary(
        studentName: 'Nila Rahman',
        studentId: 'ST-1',
        classInfo: 'Class 5',
        academicSession: '2026',
        diaries: [
          ParentDiaryEntry(
            id: 1,
            date: '2026-12-23',
            subject: 'Math',
            title: 'Homework 1',
            description: 'Page 1',
            teacherName: 'Karim',
            submissionDate: '2026-12-24',
          ),
        ],
      ),
      ParentChildDiary(
        studentName: 'Rafi Rahman',
        studentId: 'ST-2',
        classInfo: 'Class 5',
        academicSession: '2026',
        diaries: [
          ParentDiaryEntry(
            id: 2,
            date: '2026-12-23',
            subject: 'English',
            title: 'Homework 2',
            description: 'Page 2',
            teacherName: 'Karim',
            submissionDate: '2026-12-24',
          ),
          ParentDiaryEntry(
            id: 3,
            date: '2026-12-23',
            subject: 'Bangla',
            title: 'Homework 3',
            description: 'Page 3',
            teacherName: 'Karim',
            submissionDate: '2026-12-24',
          ),
        ],
      ),
    ],
  );
}

Widget _app(
  Widget home, {
  required AuthProvider auth,
  AttendanceResponse? attendance,
}) {
  final children = [
    _child(id: 1, studentId: 'ST-1', name: 'Nila Rahman', rollNo: '12'),
    _child(id: 2, studentId: 'ST-2', name: 'Rafi Rahman', rollNo: '13'),
  ];
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (context, child) => MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: auth),
        ChangeNotifierProvider<StudentProvider>(
          create: (_) => _SwitchableStudentProvider(children),
        ),
        ChangeNotifierProvider<AttendanceProvider>(
          create: (_) => _SeededAttendanceProvider(attendance ?? _attendance()),
        ),
        ChangeNotifierProvider<FeesProvider>(
          create: (_) => _SeededFeesProvider(_fees()),
        ),
        ChangeNotifierProvider<ResultProvider>(
          create: (_) => _SeededResultProvider(_results()),
        ),
        ChangeNotifierProvider<ParentDiaryProvider>(
          create: (_) => _SeededDiaryProvider(_diaries()),
        ),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => TeachersProvider()),
        ChangeNotifierProvider(create: (_) => ParentProgressProvider()),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        theme: AppTheme.lightTheme(const Locale('en')),
        home: home,
      ),
    ),
  );
}

Future<AuthProvider> _parentAuth() async {
  SharedPreferences.setMockInitialValues({
    'auth_token': 'parent-token',
    'user_role': 'parent',
    'user_id': '3',
    'user_name': 'Rahima Begum',
    'user_email': 'rahima@example.com',
  });
  final prefs = await SharedPreferences.getInstance();
  final auth = AuthProvider(prefs, deviceTokenProvider: () async => null);
  await auth.authReady;
  return auth;
}

Future<void> _flushPendingWork(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  await tester.pump(const Duration(seconds: 21));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'parent home switches dashboard data when another child is chosen',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final auth = await _parentAuth();
      await tester.pumpWidget(_app(const HomeScreen(), auth: auth));
      await tester.pump();
      await tester.pump();

      expect(find.textContaining('Nila Rahman'), findsOneWidget);
      expect(find.byKey(ChildSwitchAction.actionKey), findsOneWidget);
      expect(find.text('95%'), findsOneWidget);
      expect(find.text('0'), findsWidgets);
      expect(find.text('5.00'), findsOneWidget);
      expect(find.text('1'), findsWidgets);

      await tester.tap(find.byKey(ChildSwitchAction.actionKey));
      await tester.pumpAndSettle();
      expect(find.text('Rafi Rahman'), findsOneWidget);

      await tester.tap(find.text('Rafi Rahman'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Rafi Rahman'), findsOneWidget);
      expect(find.textContaining('Nila Rahman'), findsNothing);
      expect(find.text('50%'), findsOneWidget);
      expect(find.text('95%'), findsNothing);
      expect(find.text('2'), findsWidgets);
      expect(find.text('3.50'), findsOneWidget);
      expect(find.text('5.00'), findsNothing);

      await _flushPendingWork(tester);
    },
  );

  testWidgets('attendance screen follows the newly selected child', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = await _parentAuth();
    await tester.pumpWidget(_app(const AttendanceScreen(), auth: auth));
    await tester.pump();
    await tester.pump();

    expect(find.text('Nila Rahman'), findsWidgets);
    expect(find.text('95%'), findsOneWidget);
    expect(find.text('50%'), findsNothing);

    await tester.tap(find.byKey(ChildSwitchAction.actionKey));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rafi Rahman').last);
    await tester.pumpAndSettle();

    expect(find.text('Rafi Rahman'), findsWidgets);
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('95%'), findsNothing);

    await _flushPendingWork(tester);
  });

  testWidgets(
    'parent home still switches when records use the student database id',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final auth = await _parentAuth();
      final attendance = AttendanceResponse(
        parentName: 'Rahima Begum',
        schoolName: 'Demo School',
        totalStudents: 2,
        monthName: 'December',
        year: 2026,
        childrenAttendance: [
          ChildAttendance(
            studentName: 'Nila Rahman',
            studentId: '1',
            classInfo: 'Class 5',
            summary: AttendanceSummary(
              totalRecords: 20,
              present: 19,
              absent: 1,
              late: 0,
              attendanceRate: '95%',
            ),
            attendanceLog: const [],
          ),
          ChildAttendance(
            studentName: 'Rafi Rahman',
            studentId: '2',
            classInfo: 'Class 5',
            summary: AttendanceSummary(
              totalRecords: 20,
              present: 10,
              absent: 10,
              late: 0,
              attendanceRate: '50%',
            ),
            attendanceLog: const [],
          ),
        ],
      );
      await tester.pumpWidget(
        _app(const HomeScreen(), auth: auth, attendance: attendance),
      );
      await tester.pump();
      await tester.pump();

      expect(find.text('95%'), findsOneWidget);

      await tester.tap(find.byKey(ChildSwitchAction.actionKey));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rafi Rahman'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Rafi Rahman'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);
      expect(find.text('95%'), findsNothing);

      await _flushPendingWork(tester);
    },
  );
}
