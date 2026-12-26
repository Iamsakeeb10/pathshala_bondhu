import 'admin_access_policy.dart';
import 'admin_module_access.dart';

const List<String> adminClassesModules = [
  'classes',
  'class',
  'classes_batches',
  'classes & batches',
  'classes batches',
  'classes_subjects',
  'classes & subjects',
  'classes_subjects',
  'classessubjects',
  'academic_setup',
  'academic setup',
];

const List<String> adminExamModules = [
  'exams',
  'exam',
  'exams_grading',
  'exams & grading',
  'examsgrading',
  'examinations',
  'examination',
  'exams_results',
  'exams & results',
  'academic_exams',
];

const List<String> adminResultModules = [
  'results',
  'result',
  'exams_grading',
  'exams & grading',
  'examsgrading',
  'exams_results',
  'exams & results',
];

const List<String> adminExamRoutineModules = [
  'exam_routines',
  'exam routine',
  'examroutines',
  'exams_grading',
  'exams & grading',
  'examsgrading',
  'exams',
  'exam',
];

const List<String> adminClassRoutineModules = [
  'routines',
  'routine',
  'class_routines',
  'class routine',
  'classroutines',
  'classroutine',
];

const List<String> adminDiaryModules = [
  'diaries',
  'diary',
  'class_diaries',
  'class diary',
  'classdiary',
  'classdiaries',
];

const List<String> adminRoutinesModules = [
  ...adminClassRoutineModules,
  ...adminExamRoutineModules,
  ...adminDiaryModules,
  'routines_diary',
  'routines & diaries',
];

const List<String> adminQuestionsModules = [
  'questions',
  'question',
  'question_bank',
  'question bank',
  'questionbank',
  'questions_bank',
];

const List<String> adminTeachersModules = [
  'teachers',
  'teacher',
  'teacher_management',
  'teacher management',
];

const List<String> adminEmployeesModules = [
  'employees',
  'employee',
  'employee_management',
  'employee management',
];

const List<String> adminQrModules = [
  'smart_attendance',
  'smartattendance',
  'smart attendance',
  'qr',
  'qr_codes',
  'qr codes',
];

const List<String> adminExpenseModules = [
  'expenses_finance',
  'expensesfinance',
  'expenses & finance',
  'expenses',
  'expense',
  'finances',
  'finance',
  'income_expense',
  'accounting',
];

const List<String> _classesFeatures = [];
const List<String> _examFeatures = [
  'exams_grading',
  'exams & grading',
  'exams',
  'results',
];
const List<String> _resultFeatures = [
  'results',
  'exams_grading',
  'exams & grading',
];
const List<String> _examRoutineFeatures = [
  'exams_grading',
  'exams & grading',
  'exams',
];
const List<String> _classRoutineFeatures = [
  'class_routine',
  'class routine',
  'routines',
];
const List<String> _diaryFeatures = ['class_diary', 'class diary', 'diary'];
const List<String> _questionFeatures = [
  'question_bank',
  'question bank',
  'questions',
];
const List<String> _employeeFeatures = [
  'employees',
  'employees_management',
  'employee',
];
const List<String> _qrFeatures = [
  'smart_attendance',
  'smart attendance',
  'smartattendance',
];
const List<String> _expenseFeatures = [
  'expenses_finance',
  'expenses & finance',
  'expenses',
  'finance',
];
const List<String> _transferFeatures = [
  'transfer_certificate',
  'transfer certificate',
  'transfer_certificates',
];

bool _hasFeature(AdminAccessPolicy policy, List<String> candidates) {
  if (candidates.isEmpty) return true;
  return policy.features.matchesAny(candidates);
}

bool _allowed(
  AdminAccessPolicy policy,
  List<String> modules,
  AdminAction action, {
  List<String> features = const [],
  String? route,
}) {
  if (route != null && policy.isRouteDenied(route)) return false;
  if (!_hasFeature(policy, features)) return false;
  return canAdminAction(policy, modules, action);
}

bool canViewAdminClasses(AdminAccessPolicy policy, AdminAction action) =>
    _allowed(
      policy,
      adminClassesModules,
      action,
      features: _classesFeatures,
      route: '/admin/classes',
    );

const List<String> adminSessionModules = [
  'sessions',
  'session',
  'academic_sessions',
  'academic sessions',
  'sessions_semesters',
  'sessions & semesters',
  'sessionssemesters',
];

bool canViewAdminSessions(AdminAccessPolicy policy, AdminAction action) =>
    _allowed(
      policy,
      adminSessionModules,
      action,
      features: _classesFeatures,
      route: '/admin/academic-sessions',
    );

bool canViewAdminExams(AdminAccessPolicy policy, AdminAction action) =>
    _allowed(
      policy,
      adminExamModules,
      action,
      features: _examFeatures,
      route: '/admin/exams',
    );

bool canViewAdminResults(AdminAccessPolicy policy, AdminAction action) =>
    _allowed(
      policy,
      adminResultModules,
      action,
      features: _resultFeatures,
      route: '/admin/results',
    );

bool canViewAdminExamRoutines(AdminAccessPolicy policy, AdminAction action) =>
    _allowed(
      policy,
      adminExamRoutineModules,
      action,
      features: _examRoutineFeatures,
      route: '/admin/routines/exam',
    );

bool canViewAdminClassRoutines(AdminAccessPolicy policy, AdminAction action) =>
    _allowed(
      policy,
      adminClassRoutineModules,
      action,
      features: _classRoutineFeatures,
      route: '/admin/routines/class',
    );

bool canViewAdminDiary(AdminAccessPolicy policy, AdminAction action) =>
    _allowed(
      policy,
      adminDiaryModules,
      action,
      features: _diaryFeatures,
      route: '/admin/diaries',
    );

bool canViewAdminRoutines(AdminAccessPolicy policy, AdminAction action) =>
    canViewAdminClassRoutines(policy, action) ||
    canViewAdminExamRoutines(policy, action) ||
    canViewAdminDiary(policy, action) ||
    _allowed(
      policy,
      adminRoutinesModules,
      action,
      features: [
        ..._classRoutineFeatures,
        ..._examRoutineFeatures,
        ..._diaryFeatures,
      ],
      route: '/admin/routines',
    );

bool canViewAdminQuestions(AdminAccessPolicy policy, AdminAction action) =>
    _allowed(
      policy,
      adminQuestionsModules,
      action,
      features: _questionFeatures,
      route: '/admin/questions',
    );

bool canViewAdminTeachers(AdminAccessPolicy policy, AdminAction action) =>
    _allowed(policy, adminTeachersModules, action, route: '/admin/teachers');

bool canViewAdminEmployees(AdminAccessPolicy policy, AdminAction action) =>
    _allowed(
      policy,
      adminEmployeesModules,
      action,
      features: _employeeFeatures,
      route: '/admin/employees',
    );

bool canViewAdminQr(AdminAccessPolicy policy, AdminAction action) => _allowed(
  policy,
  adminQrModules,
  action,
  features: _qrFeatures,
  route: '/admin/smart-attendance',
);

bool canViewAdminExpenses(AdminAccessPolicy policy, AdminAction action) {
  if (!policy.canSeeFinance) return false;
  return _allowed(
    policy,
    adminExpenseModules,
    action,
    features: _expenseFeatures,
    route: '/admin/expenses',
  );
}

bool canMarkStudentLeft(AdminAccessPolicy policy) {
  if (!_hasFeature(policy, _transferFeatures)) return false;
  return _allowed(
    policy,
    const [
      'transfer_certificates',
      'transfer_certificate',
      'transfer certificates',
      'transfer certificate',
      'transfercertificate',
      'transfercertificates',
    ],
    AdminAction.create,
    features: _transferFeatures,
    route: '/admin/transfer-certificates',
  );
}
