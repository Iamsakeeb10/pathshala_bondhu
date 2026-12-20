/// A request from the Home tab to open a section of another admin tab.
class AdminNavigationRequest {
  final String tab;
  final String? section;
  final String? admissionId;
  final bool openAdmissionForm;
  final int sequence;

  const AdminNavigationRequest({
    required this.tab,
    required this.sequence,
    this.section,
    this.admissionId,
    this.openAdmissionForm = false,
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
}

/// Maps a menu `api_path` to a destination that already has a screen.
AdminHomeDestination? adminDestinationForPath(String path) {
  final value = path.toLowerCase();
  if (value.contains('/transfer-certificate')) return null;
  if (value.contains('/smart-attendance')) return null;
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
  if (value.contains('/fee-collections') || value.contains('/finances')) {
    return AdminHomeDestination.otherFees;
  }
  if (value.contains('/admissions')) return AdminHomeDestination.admissions;
  if (value.contains('/students')) return AdminHomeDestination.students;
  if (value.contains('/parents')) return AdminHomeDestination.parents;
  if (value.endsWith('/profile') && !value.contains('/school/')) {
    return AdminHomeDestination.profile;
  }
  return null;
}
