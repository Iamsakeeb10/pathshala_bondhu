/// A request from the Home tab to open a section of another admin tab.
class AdminNavigationRequest {
  final String tab;
  final String? section;
  final String? admissionId;
  final bool openAdmissionForm;
  final bool refreshLists;
  final int sequence;

  /// English month name, such as `December`, when the destination should
  /// open on one billing or cash period.
  final String? month;
  final int? year;
  final String? status;

  /// `income` or `expenses` when opening Income & Expenses.
  final String? accountingTab;

  /// True when the home card is an all-time total rather than this month.
  final bool allPeriods;

  const AdminNavigationRequest({
    required this.tab,
    required this.sequence,
    this.section,
    this.admissionId,
    this.openAdmissionForm = false,
    this.refreshLists = false,
    this.month,
    this.year,
    this.status,
    this.accountingTab,
    this.allPeriods = false,
  });
}

enum AdminHomeDestination {
  students,
  admissions,
  parents,
  monthlyFees,
  dues,
  otherFees,
  feeTypes,
  classFees,
  reports,
  admissionForm,
  collectFee,
  profile,
  studentAttendance,
  teacherAttendance,
  attendance,
  leaves,
  sendNotice,
  sentHistory,
  classes,
  teachers,
  employees,
  exams,
  qr,
  incomeExpenses,
  routines,
  diary,
  examRoutine,
  questions,
  inbox,
  studentProgress,
  sessions,
  subjects,
}

/// Maps a menu `api_path` to a destination that already has a screen.
AdminHomeDestination? adminDestinationForPath(String path) {
  final value = path.toLowerCase();
  if (value.contains('/transfer-certificate')) return null;
  if (value.contains('/smart-attendance')) return AdminHomeDestination.qr;
  if (value.contains('/diar')) return AdminHomeDestination.diary;
  if (value.contains('/routines') || value.contains('/routine')) {
    return value.contains('/exam')
        ? AdminHomeDestination.examRoutine
        : AdminHomeDestination.routines;
  }
  if (value.contains('/exam-routine')) {
    return AdminHomeDestination.examRoutine;
  }
  if (value.contains('/student-progress')) {
    return AdminHomeDestination.studentProgress;
  }
  if (value.contains('/questions')) return AdminHomeDestination.questions;
  if (value.contains('/expenses')) return AdminHomeDestination.incomeExpenses;
  if (value.contains('/academic/exams') ||
      value.contains('/exams') ||
      value.contains('/results')) {
    return AdminHomeDestination.exams;
  }
  if (value.contains('/employees')) return AdminHomeDestination.employees;
  if (value.contains('/teachers')) return AdminHomeDestination.teachers;
  if (value.contains('/academic-session')) {
    return AdminHomeDestination.sessions;
  }
  if (value.contains('/grade-system') || value.contains('/subject')) {
    return AdminHomeDestination.subjects;
  }
  if (value.contains('/classes')) return AdminHomeDestination.classes;
  if (value.contains('/student-attendance')) {
    return AdminHomeDestination.studentAttendance;
  }
  if (value.contains('/teacher-attendance')) {
    return AdminHomeDestination.teacherAttendance;
  }
  if (value.contains('/leaves/types')) return null;
  if (value.contains('/leaves') || value.endsWith('/leave')) {
    return AdminHomeDestination.leaves;
  }
  if (value.contains('/notifications/history')) {
    return AdminHomeDestination.sentHistory;
  }
  if (value == '/notifications' ||
      value.endsWith('/notifications/received') ||
      value.contains('/notifications/inbox')) {
    return AdminHomeDestination.inbox;
  }
  if (value.contains('/notifications') || value.contains('/notice')) {
    return AdminHomeDestination.sendNotice;
  }
  if (value.contains('/students/import')) return null;
  if (value.contains('/monthly-fees/unpaid')) return AdminHomeDestination.dues;
  if (value.contains('/monthly-fees/class-report') ||
      value.contains('/monthly-fees/student-report')) {
    return AdminHomeDestination.reports;
  }
  if (value.contains('/monthly-fee-amounts')) {
    return AdminHomeDestination.classFees;
  }
  if (value.contains('/monthly-fees')) {
    return AdminHomeDestination.monthlyFees;
  }
  if (value.contains('/fee-types')) return AdminHomeDestination.feeTypes;
  if (value.contains('/fee-collections')) return AdminHomeDestination.otherFees;
  if (value.contains('/finances')) return AdminHomeDestination.incomeExpenses;
  if (value.contains('/admissions')) return AdminHomeDestination.admissions;
  if (value.contains('/students')) return AdminHomeDestination.students;
  if (value.contains('/parents')) return AdminHomeDestination.parents;
  if (value.endsWith('/profile') && !value.contains('/school/')) {
    return AdminHomeDestination.profile;
  }
  return null;
}
