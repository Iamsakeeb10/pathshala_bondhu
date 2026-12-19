/// Centralized asset path constants so call sites never hardcode paths.
class AppAssets {
  AppAssets._();

  static const String logoSvg = 'assets/svg/brickbox_logo.svg';
  static const String eye = 'assets/svg/eye.svg';
  static const String eyeOff = 'assets/svg/eye_off.svg';
  static const String error = 'assets/svg/error.svg';
  static const String noWifi = 'assets/svg/no_wifi.svg';
  static const String search = 'assets/svg/search.svg';

  /// Back chevron for the search screen. Filename keeps the designer typo.
  static const String searchBack = 'assets/svg/seach_back.svg';
  static const String searchClose = 'assets/svg/search_close.svg';

  static const String dashboard = 'assets/svg/dashboard.svg';
  static const String pending = 'assets/svg/pending.svg';
  static const String schedule = 'assets/svg/schedule.svg';
  static const String report = 'assets/svg/report.svg';
  static const String employee = 'assets/svg/employee.svg';
  /// Staff bottom-nav My History tab icon.
  static const String myHistory = 'assets/svg/my_history.svg';
  static const String menu = 'assets/svg/menu.svg';
  static const String defaultAvatar = 'assets/svg/default_avatar.svg';

  /// Full hexagon placeholder (shape + border + silhouette + shadow).
  /// Use as-is when a profile has no photo — do not clip into another hexagon.
  static const String hexagonProfilePhotoDefault =
      'assets/svg/hexagon_profile_photo_default.svg';

  static const String avatar = 'assets/images/avatar.png';

  /// Admin Employee list — filter / create / sheet checkbox.
  static const String filter = 'assets/svg/filter.svg';
  static const String create = 'assets/svg/create.svg';
  static const String sheetCheck = 'assets/svg/sheet_check.svg';

  /// Carousel chevrons. Only the disabled left arrow was exported, so both
  /// states are drawn from [arrowLeft] and recoloured via `AppSvgIcon`.
  static const String arrowLeft = 'assets/svg/left_arrow_disabled.svg';
  static const String arrowRight = 'assets/svg/right_arrow.svg';

  /// Attendance punch methods, keyed by `AttendancePunchMethod`.
  static const String faceRecognition = 'assets/svg/face_recognition.svg';
  static const String fingerprint = 'assets/svg/fingerprint.svg';
  static const String fingerprintEmpty = 'assets/svg/fingerprint_empty.svg';
  static const String fingerprintDevice = 'assets/svg/fingerprint_device.svg';
  static const String rfId = 'assets/svg/rf_id.svg';
  static const String createRf = 'assets/svg/create_rf.svg';
  static const String rfEdit = 'assets/svg/rf_edit.svg';
  static const String rfCard = 'assets/images/rf_card.png';

  /// Admin user profile — app bar and action grid.
  static const String appBarBack = 'assets/svg/appbar_back.svg';
  static const String appBarEdit = 'assets/svg/appbar_edit.svg';
  static const String manualEntry = 'assets/svg/manual_entry.svg';
  static const String applyLate = 'assets/svg/apply_late.svg';
  static const String applyLeave = 'assets/svg/apply_leave.svg';
  static const String earlyExit = 'assets/svg/early_exit.svg';
  /// History Early Exit tab list leading icon (white glyph on grey circle).
  static const String earlyExitTab = 'assets/svg/early_exit_tab.svg';
  static const String enroll = 'assets/svg/enroll.svg';
  static const String enrolledDevice = 'assets/svg/enrolled_device.svg';
  static const String enrolledDeviceSheetIcon =
      'assets/svg/enrolled_device_sheet_icon.svg';
  static const String mobilePunch = 'assets/svg/mobile_punch.svg';

  /// Mobile Punch screen — hold-button fingerprint glyph.
  static const String fingerPrint = 'assets/svg/finger_print.svg';

  /// Mobile Punch status header — phone + fingerprint illustration.
  static const String attendanceIconPunch =
      'assets/svg/attendance_icon_punch.svg';

  /// Mobile Punch map — re-center / current GPS control (raster).
  static const String currentGps = 'assets/images/current_gps.png';

  /// Fake / placeholder mobile-punch entry & exit scene photo.
  static const String entryExitPhoto = 'assets/images/entry_exit.png';
  static const String reportCard = 'assets/svg/report_card.svg';
  static const String history = 'assets/svg/history.svg';

  /// Attendance report — entry / exit / hours and day-status calendars.
  static const String entry = 'assets/svg/in_out.svg';
  static const String exit = 'assets/svg/out_in.svg';

  /// Attendance day-detail ticket — branded green / purple door icons.
  static const String attendanceDayEntry = 'assets/svg/entry.svg';
  static const String attendanceDayExit = 'assets/svg/exit.svg';
  static const String time = 'assets/svg/time.svg';
  static const String arrowUpDown = 'assets/svg/arrow_up_down.svg';
  static const String calendarReport = 'assets/svg/calendar_report.svg';
  static const String calendarCheck = 'assets/svg/calendar_check.svg';
  static const String calendarClose = 'assets/svg/calendar_close.svg';
  static const String contactProfile = 'assets/svg/contact_profile.svg';

  /// Edit profile — close, avatar upload, and image-picker actions.
  static const String close = 'assets/svg/close.svg';
  static const String imageUpload = 'assets/svg/image_upload.svg';
  static const String uploadGallery = 'assets/svg/upload_gallery.svg';
  static const String uploadPhoto = 'assets/svg/upload_photo.svg';
  static const String editProfileCalendar =
      'assets/svg/edit_profile_calendar.svg';
  static const String editProfileCamera =
      'assets/svg/edit_profile_camera.svg';

  /// Success confirmation dialog checkmark (green circle).
  static const String check = 'assets/svg/check.svg';

  /// Warning triangle for blocking / alert dialogs (red stroke).
  static const String dialogWarning = 'assets/svg/dialog_warning.svg';

  /// Approval timeline status icons (white glyphs on colored circles).
  static const String timelineCheck = 'assets/svg/timeline_check.svg';
  static const String timelineCross = 'assets/svg/timeline_cross.svg';

  /// Apply leave / early exit form.
  static const String fileUpload = 'assets/svg/file_upload.svg';
  static const String profileIcon = 'assets/svg/profile_icon.svg';
  static const String categoryCheck = 'assets/svg/category_check.svg';

  /// Pending approval list — date row calendar glyph.
  static const String approvalCalendar = 'assets/svg/approval_calendar.svg';

  /// History Details — leave row leading + status glyphs (baked fills).
  static const String approvalLeave = 'assets/svg/approval_leave.svg';
  static const String approvalPending = 'assets/svg/approval_pending.svg';
  static const String approvalApproved = 'assets/svg/approval.svg';
  static const String approvalDeny = 'assets/svg/approval_deny.svg';

  /// History Details app-bar calendar.
  static const String historyCalendar = 'assets/svg/history_calendar.svg';

  /// Admin More sheet — menu list and action grid.
  static const String settings = 'assets/svg/settings.svg';
  static const String helpAndSupport = 'assets/svg/help_and_support.svg';
  static const String logOut = 'assets/svg/log_out.svg';

  /// Profile modal bottom sheet — My Profile row icon.
  static const String modalProfile = 'assets/svg/modal_profile.svg';
  static const String createUser = 'assets/svg/create_user.svg';
  static const String directory = 'assets/svg/directory.svg';

  /// Devices list row leading icon (singular device / biometric reader).
  static const String device = 'assets/svg/device.svg';

  /// Employee Directory list row — call / email action circles.
  static const String call = 'assets/svg/call.svg';
  static const String email = 'assets/svg/email.svg';

  /// Admin My Dashboard — contact info row icons.
  static const String mobile = 'assets/svg/mobile.svg';
  static const String emailThird = 'assets/svg/email_third.svg';
  static const String emailTwo = 'assets/svg/email_two.svg';
  static const String blood = 'assets/svg/blood.svg';

  /// Admin Settings — list row icons.
  static const String globe = 'assets/svg/globe.svg';
  static const String password = 'assets/svg/password.svg';
  static const String department = 'assets/svg/department.svg';
  static const String office = 'assets/svg/office.svg';
  static const String roles = 'assets/svg/roles.svg';
  static const String arrowRightSettings =
      'assets/svg/arrow_right_settings.svg';
  static const String arrowDown = 'assets/svg/arrow_down.svg';

  /// Admin org catalog — row delete action.
  static const String trash = 'assets/svg/trash.svg';

  /// Create Employee — gender chips.
  static const String male = 'assets/svg/male.svg';
  static const String female = 'assets/svg/female.svg';
  static const String others = 'assets/svg/others.svg';

  /// Report / My Report empty state (clock + bars, 56×56).
  static const String reportEmpty = 'assets/svg/my_report_empty.svg';

  /// Attendance status empty-state illustrations (56×56 legend SVGs).
  static const String emptyPresent = 'assets/svg/on_time_legend.svg';

  /// Filename keeps the designer typo (`enty` for `entry`).
  static const String emptyLateEntry = 'assets/svg/late_enty_legend.svg';
  static const String emptyAbsent = 'assets/svg/absent_legend.svg';
  static const String emptyOnLeave = 'assets/svg/on_leave_legend.svg';
  static const String emptyOffDay = 'assets/svg/off_day_legend.svg';

}
