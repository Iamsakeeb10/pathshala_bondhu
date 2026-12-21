/// Feature flags for the admin v1 scope.
///
/// Features set to `false` moved to the website or are postponed until users
/// ask for them (see `ADMIN_APP_IMPLEMENTATION_PLAN.md`). Keep the screen,
/// service, and provider files in the project so the features can be restored
/// by flipping a flag.
class AdminV1Flags {
  const AdminV1Flags._();

  /// Fee type add and edit in the Fee types section.
  static const bool feeTypeForm = false;

  /// Adding or editing a monthly fee amount from the class fee list.
  static const bool classFeeForm = false;

  /// Editing an other-fee receipt's lines.
  static const bool otherFeeReceiptEdit = false;

  /// Editing admission fee lines.
  static const bool admissionEdit = false;

  /// Entering leave on behalf of a teacher.
  static const bool teacherLeaveEntry = false;

  /// Viewing leave balances.
  static const bool leaveBalances = false;
}
