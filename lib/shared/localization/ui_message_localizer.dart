import 'package:flutter/material.dart';

import 'app_localizations.dart';

/// Maps known English fallback messages to localized UI text.
///
/// Service and repository layers still return English fallbacks. Screens show
/// those strings through this helper so Bangla users do not see raw English.
String localizeUiMessage(BuildContext context, String? message) {
  final l10n = AppLocalizations.of(context);
  final raw = message?.trim() ?? '';
  if (raw.isEmpty) {
    return l10n?.translate('oops_something_went_wrong') ??
        'Something went wrong. Try again.';
  }
  if (l10n == null) return raw;

  var text = raw;
  if (text.startsWith('Exception: ')) {
    text = text.substring('Exception: '.length).trim();
  }

  final key = _fallbackKeys[text];
  if (key != null) return l10n.translate(key);

  for (final entry in _prefixKeys.entries) {
    if (text.startsWith(entry.key)) return l10n.translate(entry.value);
  }
  return raw;
}

/// Localizes model fallbacks such as Unknown when a name is missing.
String localizeFallbackName(BuildContext context, String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return text;
  final l10n = AppLocalizations.of(context);
  if (l10n == null) return text;
  switch (text) {
    case 'Unknown':
      return l10n.translate('unknown');
    case 'Unknown User':
      return l10n.translate('unknown_user');
    case 'Unknown School':
      return l10n.translate('unknown_school');
    default:
      return text;
  }
}

const Map<String, String> _fallbackKeys = {
  'Invalid request. Please try again.': 'svc_invalid_request',
  'Invalid request.': 'svc_invalid_request_short',
  'Invalid request. Please check your input.': 'svc_invalid_input',
  'Exam routines not found.': 'svc_exam_routines_missing',
  'Attendance records not found.': 'svc_attendance_missing',
  'Results not found.': 'svc_results_missing',
  'Fees not found.': 'svc_fees_missing',
  'Routines not found.': 'svc_routines_missing',
  'Book list not found.': 'svc_books_missing',
  'Parents not found.': 'svc_parents_missing',
  'Teachers not found.': 'svc_teachers_missing',
  'Failed to load exam routines.': 'svc_load_exam_routines',
  'Failed to load attendance.': 'svc_load_attendance',
  'Failed to load results.': 'svc_load_results',
  'Failed to load fees.': 'svc_load_fees',
  'Failed to load routines.': 'svc_load_routines',
  'Failed to load book list.': 'svc_load_books',
  'Server error. Please try again later.': 'svc_server',
  'Server error.': 'svc_server_short',
  'Connection timeout. Please check your internet.': 'svc_timeout',
  'Connection timeout.': 'svc_timeout_short',
  'Connection timeout. Please check your internet connection.':
      'svc_timeout_connection',
  'No internet connection. Please check your network.': 'svc_offline',
  'No internet connection.': 'svc_offline_short',
  'Network error. Please check your connection.': 'svc_network',
  'Network error.': 'svc_network_short',
  'Session expired. Please login again.': 'svc_session_expired',
  'Access denied.': 'svc_access_denied',
  'Access denied. You do not have permission.': 'svc_access_denied_permission',
  'An error occurred. Please try again.': 'svc_generic',
  'Invalid credentials. Please try again.': 'svc_invalid_credentials',
  'Invalid phone number or password.': 'parent_invalid_credentials',
  'Too many attempts. Please wait a moment and try again.':
      'login_too_many_attempts',
  'Service not found. Please contact support.': 'svc_service_missing',
  'Validation error. Please check your input.': 'svc_validation',
  'Service unavailable. Please try again later.': 'svc_unavailable',
  'Server is taking too long to respond.': 'svc_server_slow',
  'Server is taking too long to respond. Please try again.':
      'svc_server_slow_retry',
  'Unauthorized. Please login again.': 'svc_unauthorized',
  'Something went wrong. Please try again.': 'svc_generic_retry',
  'The server returned an unexpected response. Please try again.':
      'admin_invalid_response',
  'The request timed out. Please try again.': 'admin_request_timeout',
  'The request was cancelled.': 'admin_request_cancelled',
  'Your session has expired. Please sign in again.': 'admin_session_expired',
  'This feature is not available for your school.': 'admin_feature_not_in_plan',
  'You do not have permission to do this.': 'admin_permission_denied',
  'Please check the highlighted fields.': 'admin_validation_error',
  'The requested item was not found.': 'admin_not_found',
  'The request could not be completed.': 'admin_request_failed',
  'Something went wrong on the server. Please try again.': 'admin_server_error',
  'Push notifications could not be enabled.': 'admin_push_token_failed',
  'Student ID is missing.': 'admin_student_id_missing',
  'Choose at least one fee line to record an admission for an existing student.':
      'admin_admission_fee_required',
  'Please check the admission date and fee lines.':
      'admin_check_admission_fees',
  'Please check the student, admission date, and fee lines.':
      'admin_check_admission_fees',
  'Failed to create diary': 'svc_diary_create',
  'Failed to update diary': 'svc_diary_update',
  'Failed to delete diary': 'svc_diary_delete',
  'Failed to fetch diaries': 'svc_diary_fetch',
  'Failed to load diaries': 'svc_diary_load',
  'Failed to fetch diary details': 'svc_diary_details',
  'Failed to fetch diary': 'svc_diary_one',
  'Failed to load diary options': 'svc_diary_options',
  'Failed to fetch routines': 'svc_routines_fetch',
  'Teacher ID not found. Please login again.': 'svc_teacher_id_missing',
  'Failed to load questions': 'svc_questions_load',
  'Failed to load question': 'svc_question_load',
  'Authentication failed': 'svc_qb_auth_failed',
  'Failed to create question': 'svc_qb_create',
  'Failed to update question': 'svc_qb_update',
  'Failed to delete question': 'svc_qb_delete',
  'Failed to restore question': 'svc_qb_restore',
  'Session expired, please login again': 'svc_session_expired',
  'User not authenticated': 'user_not_authenticated',
  'Failed to initialize chat': 'failed_init_chat',
  'Chat service not initialized': 'chat_service_not_ready',
  'Not connected to chat service': 'chat_not_connected',
  'Not connected to server': 'chat_not_connected',
  'Unknown User': 'unknown_user',
  'Cannot view future attendance': 'future_date_not_allowed',
  'Invalid QR card.': 'scan_invalid_card',
  'No internet connection': 'svc_offline_short',
  'Authentication failed. Please try again.': 'svc_qb_auth_failed',
  'Invalid email or password': 'svc_invalid_credentials',
  'No authentication token found': 'user_not_authenticated',
  'Unauthorized: Invalid token': 'svc_unauthorized',
  'Question not found': 'svc_question_not_found',
  'You don\'t have permission to perform this action': 'svc_qb_forbidden',
  'Message cannot be empty': 'chat_message_empty',
  'Token or user ID missing': 'chat_token_missing',
};

const Map<String, String> _prefixKeys = {
  'Failed to fetch classes:': 'svc_classes_fetch',
  'Failed to fetch sessions:': 'svc_sessions_fetch',
  'Failed to send message:': 'failed_send_message',
  'Failed to pick image:': 'failed_pick_image',
  'Failed to load academic sessions:': 'svc_sessions_fetch',
  'Failed to load classes:': 'svc_classes_fetch',
  'Failed to load students:': 'svc_generic',
  'Failed to load attendance history:': 'svc_load_attendance',
  'Failed to fetch parents:': 'svc_parents_missing',
  'Failed to fetch teachers:': 'svc_teachers_missing',
  'Failed to fetch conversations:': 'could_not_load_conversations',
  'Failed to submit attendance:': 'svc_load_attendance',
  'Failed to connect:': 'chat_not_connected',
  'Failed to reconnect to server': 'chat_not_connected',
  'Failed to process message:': 'failed_send_message',
  'Failed to request message history:': 'could_not_load_conversations',
  'Failed to mark seen:': 'svc_generic',
  'Unexpected error': 'svc_generic',
  'Error fetching': 'svc_generic',
  'Error marking': 'svc_generic',
  'An unexpected error occurred': 'svc_generic',
  'HTTP ': 'svc_generic',
};
