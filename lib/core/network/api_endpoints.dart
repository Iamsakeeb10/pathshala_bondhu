/// API endpoint constants for PathShala Bondhu
class ApiEndpoints {
  // Private constructor to prevent instantiation
  ApiEndpoints._();

  // Base URL
  static const String baseUrl = 'https://pathshalabondhu.top/api/v1';
  // Base URL without v1 (for app update only)
  static const String baseUrlWithoutV1 = 'https://pathshalabondhu.top/api';

  // ========== Authentication Endpoints ==========

  /// Teacher login endpoint
  /// POST: { "email": "string", "password": "string", "device_id": "string" }
  static const String teacherLogin = '/teacher/login';

  /// Parent login endpoint
  /// POST: { "phone": "string", "parent_id"?: "string", "password": "string", "device_id"?: "string" }
  static const String parentLogin = '/parent/login';

  /// Register FCM device token for teacher push notifications
  /// POST with Bearer token
  static const String teacherDeviceToken = '/teacher/device-token';

  /// Register FCM device token for parent push notifications
  /// POST with Bearer token
  static const String parentDeviceToken = '/parent/device-token';

  /// Get parent profile
  /// GET with Bearer token
  static const String parentMe = '/parent/me';

  /// Update parent profile
  /// PUT with Bearer token
  /// Body: { "father_name": "...", ... }
  static const String parentProfileUpdate = '/parent/profile';

  /// Get teacher profile
  /// GET with Bearer token
  static const String teacherMe = '/teacher/me';

  /// Update teacher profile
  /// PUT with Bearer token
  /// Body: { "name": "...", ... }
  static const String teacherProfileUpdate = '/teacher/profile';

  /// Sign out teacher and revoke the token
  static const String teacherLogout = '/teacher/logout';

  /// Sign out parent and revoke the token
  static const String parentLogout = '/parent/logout';

  /// Scan a student QR card (teacher)
  static const String teacherSmartAttendanceScan =
      '/teacher/smart-attendance/scan';

  /// Today's QR scans (teacher)
  static const String teacherSmartAttendanceToday =
      '/teacher/smart-attendance/today';

  /// Teacher leave types and applications
  static const String teacherLeaves = '/teacher/leaves';

  /// Cancel a pending teacher leave application
  static String teacherLeaveCancel(String id) => '/teacher/leaves/$id/cancel';

  /// Child leave applications for parents
  static const String studentLeaves = '/student/leaves';

  /// Teacher rating sheet and save for student progress
  static const String teacherProgress = '/teacher/progress';

  /// Parent daily, weekly, or monthly student progress
  static const String studentProgress = '/student/progress';

  /// Best students of the school for parents and teachers
  static const String progressToppers = '/progress/toppers';

  /// Admin student progress list and toppers
  static const String adminStudentProgress = '/admin/student-progress';

  /// Admin progress of one student
  static String adminStudentProgressDetail(String student) =>
      '/admin/student-progress/$student';

  /// Cancel a pending child leave application
  static String studentLeaveCancel(String id) => '/student/leaves/$id/cancel';

  // ========== Admin Endpoints ==========

  /// Admin, accountant, and staff login
  /// POST: { "email": "string", "password": "string", "device_id": "string" }
  static const String adminLogin = '/admin/login';

  /// Get admin/accountant/staff profile, school, features, access, and menu
  /// GET with Bearer token
  static const String adminMe = '/admin/me';

  /// Revoke current admin session token
  /// POST with Bearer token
  static const String adminLogout = '/admin/logout';

  /// Get admin/accountant/staff profile
  /// GET with Bearer token
  static const String adminProfile = '/admin/profile';

  /// Update admin/accountant/staff profile
  /// PATCH with Bearer token
  static const String adminProfileUpdate = '/admin/profile';

  /// Change admin/accountant/staff password
  /// PUT with Bearer token
  static const String adminPassword = '/admin/password';

  /// Register FCM device token for admin push notifications
  /// POST with Bearer token
  static const String adminDeviceToken = '/admin/device-token';

  /// Admin dashboard summary
  /// GET with Bearer token
  static const String adminDashboard = '/admin/dashboard';

  /// Admin student attendance list
  /// GET with Bearer token
  static const String adminStudentAttendance = '/admin/student-attendance';

  /// Admin teacher attendance list
  /// GET with Bearer token
  static const String adminTeacherAttendance = '/admin/teacher-attendance';

  /// Admin leave applications
  /// GET with Bearer token
  static const String adminLeaves = '/admin/leaves';

  /// Admin unpaid monthly fees (dues)
  /// GET with Bearer token
  static const String adminUnpaidMonthlyFees = '/admin/monthly-fees/unpaid';

  /// Admin collected monthly, admission, and other fees. Also the income list.
  /// GET with Bearer token
  static const String adminFeesCollected = '/admin/fees/collected';

  /// Admin students list and create
  /// GET: search, class_id, status (current | left), page
  /// POST multipart: admit a student with parent
  static const String adminStudents = '/admin/students';

  /// Admin student form options for a new admission
  static const String adminStudentCreateOptions = '/admin/students/create';

  /// Admin student detail, update, and edit form options
  static String adminStudent(String student) => '/admin/students/$student';
  static String adminStudentEditOptions(String student) =>
      '/admin/students/$student/edit';

  /// Search existing parents while admitting a sibling
  static const String adminStudentSearchParents =
      '/admin/students/search-parents';

  /// Typed-row bulk import
  static const String adminStudentImportGrid = '/admin/students/import/grid';

  /// Admin admissions list and create
  static const String adminAdmissions = '/admin/admissions';

  /// Admin admission form options
  static const String adminAdmissionCreateOptions = '/admin/admissions/create';

  /// Admin admission detail, update, and edit form options
  static String adminAdmission(String admission) =>
      '/admin/admissions/$admission';
  static String adminAdmissionEditOptions(String admission) =>
      '/admin/admissions/$admission/edit';

  /// Admin parents list and create
  static const String adminParents = '/admin/parents';

  /// Admin parent create form options
  static const String adminParentCreateOptions = '/admin/parents/create';

  /// Admin parent detail and update
  static String adminParent(String parent) => '/admin/parents/$parent';

  /// Admin parent edit form: current values and form options
  static String adminParentEditOptions(String parent) =>
      '/admin/parents/$parent/edit';

  /// Admin class list
  static const String adminClasses = '/admin/classes';

  /// Admin monthly fee payments list and record
  static const String adminMonthlyFees = '/admin/monthly-fees';

  /// Admin monthly fee form options
  static const String adminMonthlyFeeCreateOptions =
      '/admin/monthly-fees/create';

  /// Admin monthly fees class and student reports
  static const String adminMonthlyFeesClassReport =
      '/admin/monthly-fees/class-report';
  static const String adminMonthlyFeesStudentReport =
      '/admin/monthly-fees/student-report';

  /// Admin monthly fee detail, update, edit options, and receipt
  static String adminMonthlyFee(String id) => '/admin/monthly-fees/$id';
  static String adminMonthlyFeeEditOptions(String id) =>
      '/admin/monthly-fees/$id/edit';
  static String adminMonthlyFeeReceipt(String id) =>
      '/admin/monthly-fees/$id/pdf';

  /// Admin class monthly tuition amounts
  static const String adminMonthlyFeeAmounts = '/admin/monthly-fee-amounts';
  static const String adminMonthlyFeeAmountCreateOptions =
      '/admin/monthly-fee-amounts/create';
  static const String adminMonthlyFeeAmountLookup =
      '/admin/monthly-fee-amounts/get-amount';
  static String adminMonthlyFeeAmount(String id) =>
      '/admin/monthly-fee-amounts/$id';
  static String adminMonthlyFeeAmountEditOptions(String id) =>
      '/admin/monthly-fee-amounts/$id/edit';

  /// Admin other fee collection form and students
  static const String adminFeeCollections = '/admin/fee-collections';
  static const String adminFeeCollectionCreateOptions =
      '/admin/fee-collections/create';
  static const String adminFeeCollectionStudents =
      '/admin/fee-collections/get-students';

  /// Admin fee types list and form
  static const String adminFeeTypes = '/admin/fee-types';
  static const String adminFeeTypeCreateOptions = '/admin/fee-types/create';
  static String adminFeeType(String id) => '/admin/fee-types/$id';
  static String adminFeeTypeEditOptions(String id) =>
      '/admin/fee-types/$id/edit';

  /// Admin income records (other fee receipts)
  static const String adminFinances = '/admin/finances';
  static const String adminFinancesPdf = '/admin/finances/pdf';
  static String adminFinance(String id) => '/admin/finances/$id';
  static String adminFinanceEditOptions(String id) =>
      '/admin/finances/$id/edit';

  /// Admin students of a class for fee screens
  static const String adminStudentsByClass = '/admin/students-by-class';

  /// Admin send notification (fee reminders)
  static const String adminNotificationsSend = '/admin/notifications/send';
  static const String adminNotificationOptions = '/admin/notifications';

  /// Admin notification recipients and sent history
  static const String adminNotificationStudents =
      '/admin/notifications/get-students';
  static const String adminNotificationTeachers =
      '/admin/notifications/get-teachers';
  static const String adminNotificationHistory = '/admin/notifications/history';

  /// Admin student attendance sheet, records, correction, and monthly report
  static const String adminStudentAttendanceCreate =
      '/admin/student-attendance/create';
  static const String adminStudentAttendanceMonthlyReport =
      '/admin/student-attendance/report/monthly';
  static String adminStudentAttendanceRecord(String id) =>
      '/admin/student-attendance/$id';
  static String adminStudentAttendanceEditOptions(String id) =>
      '/admin/student-attendance/$id/edit';

  /// Admin teacher attendance sheet, records, correction, and monthly report
  static const String adminTeacherAttendanceCreate =
      '/admin/teacher-attendance/create';
  static const String adminTeacherAttendanceMonthlyReport =
      '/admin/teacher-attendance/report/monthly';
  static String adminTeacherAttendanceRecord(String id) =>
      '/admin/teacher-attendance/$id';
  static String adminTeacherAttendanceEditOptions(String id) =>
      '/admin/teacher-attendance/$id/edit';

  /// Admin transfer certificates (used by Student left)
  static const String adminTransferCertificates =
      '/admin/transfer-certificates';
  static const String adminTransferCertificateCreateOptions =
      '/admin/transfer-certificates/create';

  /// Admin smart attendance (QR scan, cards, reset)
  static const String adminSmartAttendanceScan = '/admin/smart-attendance/scan';
  static const String adminSmartAttendanceCards =
      '/admin/smart-attendance/cards';
  static String adminSmartAttendanceResetQr(String student) =>
      '/admin/smart-attendance/cards/$student/reset-qr';

  /// Admin teachers and employees
  static const String adminTeachers = '/admin/teachers';
  static const String adminTeacherCreateOptions = '/admin/teachers/create';
  static String adminTeacher(String id) => '/admin/teachers/$id';
  static String adminTeacherEditOptions(String id) =>
      '/admin/teachers/$id/edit';
  static const String adminEmployees = '/admin/employees';
  static String adminEmployee(String id) => '/admin/employees/$id';

  /// Admin expenses and expense types
  static const String adminExpenses = '/admin/expenses';
  static const String adminExpenseCreateOptions = '/admin/expenses/create';
  static String adminExpense(String id) => '/admin/expenses/$id';
  static String adminExpenseEditOptions(String id) =>
      '/admin/expenses/$id/edit';
  static const String adminExpenseTypes = '/admin/expense-types';

  /// Admin academic setup: classes, subjects, sessions
  static const String adminClassCreateOptions = '/admin/classes/create';
  static String adminClass(String id) => '/admin/classes/$id';
  static String adminClassEditOptions(String id) => '/admin/classes/$id/edit';
  static const String adminSubjects = '/admin/subjects';
  static const String adminSubjectCreateOptions = '/admin/subjects/create';
  static String adminSubject(String id) => '/admin/subjects/$id';
  static const String adminAcademicSessions = '/admin/academic-sessions';
  static const String adminAcademicSessionCreateOptions =
      '/admin/academic-sessions/create';
  static const String adminGradeSystems = '/admin/grade-systems';
  static const String adminGradeSystemCreateOptions =
      '/admin/grade-systems/create';

  /// Admin exams and results
  static const String adminExams = '/admin/exams';
  static const String adminExamsCreateOptions = '/admin/exams/create';
  static String adminExam(String id) => '/admin/exams/$id';
  static String adminExamEditOptions(String id) => '/admin/exams/$id/edit';
  static const String adminAcademicExams = '/admin/academic/exams';
  static const String adminAcademicExamsCreateOptions =
      '/admin/academic/exams/create';
  static String adminAcademicExam(String id) => '/admin/academic/exams/$id';
  static String adminAcademicExamEditOptions(String id) =>
      '/admin/academic/exams/$id/edit';
  static const String adminAcademicSemesters = '/admin/academic/semesters';
  static const String adminResults = '/admin/results';
  static const String adminResultCreateOptions = '/admin/results/create';
  static const String adminResultStoreStudent = '/admin/results/store-student';
  static String adminResult(String id) => '/admin/results/$id';
  static String adminResultEditOptions(String id) => '/admin/results/$id/edit';
  static String adminResultDetails(String student, String exam) =>
      '/admin/results/details/$student/$exam';
  static const String adminResultsPublishList = '/admin/results/publish-list';
  static String adminResultsPublishDetails(String classId, String examId) =>
      '/admin/results/publish-details/$classId/$examId';
  static const String adminResultsPublish = '/admin/results/publish';
  static const String adminResultsSemesters = '/admin/results/semesters';

  /// Admin routines (class and exam)
  static const String adminExamRoutines = '/admin/routines/exam';
  static const String adminExamRoutineCreateOptions =
      '/admin/routines/exam/create';
  static String adminExamRoutine(String id) => '/admin/routines/exam/$id';
  static String adminExamRoutineEditOptions(String id) =>
      '/admin/routines/exam/$id/edit';
  static const String adminClassRoutines = '/admin/routines/class';
  static const String adminClassRoutineCreateOptions =
      '/admin/routines/class/create';
  static String adminClassRoutine(String id) => '/admin/routines/class/$id';
  static String adminClassRoutineEditOptions(String id) =>
      '/admin/routines/class/$id/edit';

  /// Admin diaries (view only)
  static const String adminDiaries = '/admin/diaries';
  static String adminDiary(String id) => '/admin/diaries/$id';

  /// Admin question bank (view only)
  static const String adminQuestions = '/admin/questions';
  static const String adminQuestionsExamDetails =
      '/admin/questions/exam-details';

  /// Admin leave requests, entry, decisions, balances, and types
  static const String adminLeaveCreateOptions = '/admin/leaves/create';
  static const String adminLeaveBalances = '/admin/leaves/balances';
  static const String adminLeaveTypes = '/admin/leaves/types';
  static String adminLeaveDecide(String id) => '/admin/leaves/$id/decide';

  // ========== Parent Endpoints ==========

  /// Get parent's students list
  /// GET with Bearer token
  static const String parentStudents = '/parent/students';

  // ========== Category Endpoints ==========

  /// Get book list for all students
  /// GET with Bearer token
  static const String bookList = '/booklist';

  /// Get class routines for all students
  /// GET with Bearer token
  static const String routines = '/routines';

  /// Get exam routines for all students
  /// GET with Bearer token
  static const String examRoutines = '/exam-routines';

  /// Get student attendance with filters
  /// GET with Bearer token
  /// Query params: month_name, year
  static const String studentAttendance = '/student/attendance';

  /// Get student fees with filters
  /// POST with Bearer token
  /// Body: { "year": "string" }
  static const String studentFees = '/student/fees/monthly';

  /// Get student results for all children
  /// GET with Bearer token
  /// No query params needed - returns all children's results
  static const String studentResults = '/student/result';

  // ========== Teacher Attendance Endpoints ==========

  /// Get academic sessions for teacher
  /// GET
  static const String teacherAcademicSessions = '/teacher/academic-sessions';

  /// Get classes for teacher
  /// GET
  static const String teacherClasses = '/teacher/classes';

  /// Get subjects for teacher forms
  /// GET
  static const String subjects = '/subjects';

  /// Get students for a class and session
  /// POST: { "class_id": "1", "academic_session_id": "1" }
  static const String teacherStudents = '/teacher/students';

  /// Submit attendance OR Get History (POST)
  static const String teacherAttendance = '/teacher/attendance';

  /// Get routines for teacher
  /// GET
  static const String teacherRoutines = '/teacher/routines';

  /// Get diaries (GET) or Create diary (POST)
  /// GET/POST
  static const String teacherDiaries = '/teacher/diaries';

  /// Classes and subjects for the diary form
  static const String teacherDiaryOptions = '/teacher/diary-options';

  /// Get student diaries with date filter
  /// GET (with body): { "date": "YYYY-MM-DD" }
  static const String studentDiaries = '/student/diaries';

  // ========== Teacher Attendance Management Endpoints ==========

  /// Mark or update teacher attendance
  /// POST with Bearer token
  /// Body: {
  ///   "teacher_id": int,
  ///   "date": "YYYY-MM-DD",
  ///   "status": "present"|"absent"|"leave",
  ///   "check_in_time": "HH:mm" (optional, required if present),
  ///   "check_out_time": "HH:mm" (optional),
  ///   "remarks": "string" (optional)
  /// }
  static const String teacherAttendanceMark = '/teacher-attendance/mark';

  /// Get teacher attendance summary for a date
  /// GET with Bearer token
  /// Query params: date (YYYY-MM-DD)
  /// Returns: { total_teachers, marked_attendance, pending_attendance, present, absent, leave, attendance_percentage }
  static const String teacherAttendanceSummary = '/teacher-attendance/summary';

  /// Get teacher attendance list by date
  /// GET with Bearer token
  /// Query params: date (YYYY-MM-DD)
  /// Returns: { date, attendances: [], summary: {} }
  static const String teacherAttendanceByDate = '/teacher-attendance/by-date';

  // ========== Notification Endpoints ==========

  /// Get all notifications (paginated)
  /// GET with Bearer token
  /// Query params: per_page, type
  static const String notifications = '/notifications';

  /// Get unread notifications only
  /// GET with Bearer token
  static const String notificationsUnread = '/notifications/unread';

  /// Get unread count (for badge)
  /// GET with Bearer token
  static const String notificationsUnreadCount = '/notifications/unread/count';

  /// Mark single notification as read
  /// POST with Bearer token
  /// Path param: {id}
  static const String markNotificationRead = '/notifications/{id}/mark-read';

  /// Mark all notifications as read
  /// POST with Bearer token
  static const String markAllNotificationsRead = '/notifications/mark-all-read';

  /// Delete notification
  /// DELETE with Bearer token
  /// Path param: {id}
  static const String deleteNotification = '/notifications/{id}';

  // ========== Teachers & Parents Endpoints ==========

  /// Get teachers list (paginated)
  /// GET with Bearer token
  /// Query params: page, per_page
  static const String teachers = '/teachers';

  /// Get parents list (paginated, with optional search)
  /// GET with Bearer token
  /// Query params: page, per_page, search
  static const String parents = '/parents';

  // ========== App Update Endpoints ==========

  /// Check for app updates
  /// POST with Bearer token
  /// Body: { "current_version_code": int, "platform": "android"|"ios", "current_version": string, "device_abi": string (optional) }
  static const String checkAppUpdate = '/app/check-update';
}
