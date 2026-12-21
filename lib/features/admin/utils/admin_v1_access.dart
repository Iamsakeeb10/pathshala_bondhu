import 'admin_access_policy.dart';
import 'admin_module_access.dart';

const List<String> adminClassesModules = [
  'classes',
  'class',
  'classes_batches',
  'classes & batches',
  'classes batches',
  'academic_setup',
  'academic setup',
];

const List<String> adminExamsModules = [
  'exams',
  'exam',
  'examinations',
  'examination',
  'exams_results',
  'exams & results',
  'results',
  'result',
  'academic_exams',
];

const List<String> adminRoutinesModules = [
  'routines',
  'routine',
  'class_routines',
  'class routine',
  'exam_routines',
  'exam routine',
  'routines_diary',
  'routines & diaries',
  'diary',
  'class_diary',
  'class diary',
  'diaries',
];

const List<String> adminQuestionsModules = [
  'questions',
  'question',
  'question_bank',
  'question bank',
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
  'attendance',
  'student_attendance',
  'qr',
  'qr_codes',
  'qr codes',
];

bool canViewAdminClasses(AdminAccessPolicy policy, AdminAction action) =>
    !policy.isRouteDenied('/admin/classes') &&
    canAdminAction(policy, adminClassesModules, action);

bool canViewAdminExams(AdminAccessPolicy policy, AdminAction action) =>
    !policy.isRouteDenied('/admin/exams') &&
    canAdminAction(policy, adminExamsModules, action);

bool canViewAdminRoutines(AdminAccessPolicy policy, AdminAction action) =>
    !policy.isRouteDenied('/admin/routines') &&
    canAdminAction(policy, adminRoutinesModules, action);

bool canViewAdminQuestions(AdminAccessPolicy policy, AdminAction action) =>
    !policy.isRouteDenied('/admin/questions') &&
    canAdminAction(policy, adminQuestionsModules, action);

bool canViewAdminTeachers(AdminAccessPolicy policy, AdminAction action) =>
    policy.canViewTeachers ||
    canAdminAction(policy, adminTeachersModules, action);

bool canViewAdminEmployees(AdminAccessPolicy policy, AdminAction action) =>
    !policy.isRouteDenied('/admin/employees') &&
    canAdminAction(policy, adminEmployeesModules, action);

bool canViewAdminQr(AdminAccessPolicy policy, AdminAction action) =>
    !policy.isRouteDenied('/admin/smart-attendance') &&
    canAdminAction(policy, adminQrModules, action);

bool canViewAdminExpenses(AdminAccessPolicy policy, AdminAction action) =>
    policy.canViewIncomeExpense ||
    canAdminAction(policy, adminFinanceModules, action);

bool canMarkStudentLeft(AdminAccessPolicy policy) {
  if (policy.isRouteDenied('/admin/transfer-certificates')) return false;
  return canAdminAction(policy, const [
    'transfer_certificates',
    'transfer_certificate',
    'transfer certificates',
    'transfer certificate',
  ], AdminAction.create);
}
