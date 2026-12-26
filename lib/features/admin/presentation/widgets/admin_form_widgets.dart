import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/providers/language_provider.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/utils/image_url_helper.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/dashboard_widgets.dart';
import '../../models/admin_form_models.dart';
import 'admin_list_ui.dart';

/// Translates fallback messages that services produce without a BuildContext.
String localizeAdminError(BuildContext context, String? message) {
  final l10n = AppLocalizations.of(context)!;
  final text = message?.trim() ?? '';
  const fallbacks = <String, String>{
    'The server returned an unexpected response. Please try again.':
        'admin_invalid_response',
    'Something went wrong. Please try again.': 'admin_unexpected_error',
    'No internet connection. Please check your network.': 'admin_network_error',
    'The request timed out. Please try again.': 'admin_request_timeout',
    'The request was cancelled.': 'admin_request_cancelled',
    'Your session has expired. Please sign in again.': 'admin_session_expired',
    'This feature is not available for your school.':
        'admin_feature_not_in_plan',
    'You do not have permission to do this.': 'admin_permission_denied',
    'Please check the highlighted fields.': 'admin_validation_error',
    'The requested item was not found.': 'admin_not_found',
    'The request could not be completed.': 'admin_request_failed',
    'Something went wrong on the server. Please try again.':
        'admin_server_error',
    'Push notifications could not be enabled.': 'admin_push_token_failed',
    'Student ID is missing.': 'admin_student_id_missing',
    'Choose at least one fee line to record an admission for an existing student.':
        'admin_admission_fee_required',
    'Please check the admission date and fee lines.':
        'admin_check_admission_fees',
    'Please check the student, admission date, and fee lines.':
        'admin_check_admission_fees',
    'Invalid QR card.': 'scan_invalid_card',
  };
  if (text.isEmpty) return l10n.translate('admin_unexpected_error');
  final key = fallbacks[text];
  if (key != null) return l10n.translate(key);
  return text;
}

Future<void> shareAdminText(
  BuildContext context,
  String text, {
  required String copiedMessage,
}) async {
  var shared = false;
  try {
    shared = await launchUrl(
      Uri(scheme: 'sms', queryParameters: {'body': text}),
    );
  } catch (_) {
    shared = false;
  }
  if (!shared) {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) showAdminSnack(context, copiedMessage);
  }
}

void showAdminSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

Future<void> openAdminPhone(
  BuildContext context,
  String? rawPhone,
  String unavailableMessage,
  String failedMessage,
) async {
  final phone = rawPhone?.trim() ?? '';
  if (phone.isEmpty) {
    showAdminSnack(context, unavailableMessage);
    return;
  }
  try {
    final launched = await launchUrl(
      Uri(scheme: 'tel', path: phone),
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      showAdminSnack(context, failedMessage);
    }
  } catch (_) {
    if (context.mounted) showAdminSnack(context, failedMessage);
  }
}

String adminDateDisplay(String? raw) {
  final value = raw?.trim() ?? '';
  if (value.isEmpty) return '';
  final parsed = DateTime.tryParse(value);
  if (parsed == null) return value;
  try {
    return DateFormat('d MMM yyyy', adminDateLocale).format(parsed);
  } catch (_) {
    return DateFormat('d MMM yyyy', 'en').format(parsed);
  }
}

String adminIsoDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

String adminMoney(num value) {
  final fixed = value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(2);
  final parts = fixed.split('.');
  final digits = parts.first;
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  final decimals = parts.length > 1 ? '.${parts[1]}' : '';
  return '৳$buffer$decimals';
}

class AdminFormCard extends StatelessWidget {
  final List<Widget> children;

  const AdminFormCard({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: dashboardCardDecoration(context),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    );
  }
}

class AdminFormDropdown<T> extends StatelessWidget {
  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final String? hint;
  final String? Function(T?)? validator;

  const AdminFormDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.hint,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final hasValue = value != null && items.any((item) => item.value == value);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium),
        SizedBox(height: 8.h),
        DropdownButtonFormField<T>(
          value: hasValue ? value : null,
          isExpanded: true,
          items: items,
          onChanged: onChanged,
          validator: validator,
          dropdownColor: AppColors.surfaceOf(context),
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Theme.of(context).inputDecorationTheme.fillColor,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16.w,
              vertical: 14.h,
            ),
          ),
        ),
      ],
    );
  }
}

class AdminLabeledField extends StatelessWidget {
  final String label;
  final Widget child;

  const AdminLabeledField({
    super.key,
    required this.label,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium),
        SizedBox(height: 8.h),
        child,
      ],
    );
  }
}

class AdminPhotoField extends StatelessWidget {
  final String? imageUrl;
  final XFile? picked;
  final VoidCallback onPick;
  final VoidCallback? onClear;
  final String? errorText;

  const AdminPhotoField({
    super.key,
    this.imageUrl,
    this.picked,
    required this.onPick,
    this.onClear,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget image;
    if (picked != null) {
      image = Image.file(
        File(picked!.path),
        width: 64.w,
        height: 64.w,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _placeholder(context),
      );
    } else if (imageUrl != null && imageUrl!.trim().isNotEmpty) {
      image = Image.network(
        ImageUrlHelper.resolveAvatarUrl(imageUrl),
        width: 64.w,
        height: 64.w,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _placeholder(context),
      );
    } else {
      image = _placeholder(context);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.translate('admin_photo_optional'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        SizedBox(height: 8.h),
        Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: SizedBox(width: 64.w, height: 64.w, child: image),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onPick,
                icon: const Icon(Icons.photo_camera_outlined),
                label: Text(
                  picked == null
                      ? l10n.translate('admin_update_photo_hint')
                      : picked!.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            if (picked != null && onClear != null)
              IconButton(
                tooltip: l10n.translate('clear'),
                onPressed: onClear,
                icon: const Icon(Icons.close_rounded),
              ),
          ],
        ),
        if (errorText != null) ...[
          SizedBox(height: 6.h),
          Text(
            errorText!,
            style: TextStyle(fontSize: 12.sp, color: AppColors.error),
          ),
        ],
      ],
    );
  }

  Widget _placeholder(BuildContext context) {
    return Container(
      color: AppColors.borderOf(context),
      alignment: Alignment.center,
      child: Icon(
        Icons.person_outline_rounded,
        color: AppColors.mutedOf(context),
      ),
    );
  }
}

Future<XFile?> pickAdminPhoto() async {
  return ImagePicker().pickImage(
    source: ImageSource.gallery,
    imageQuality: 80,
    maxWidth: 1600,
  );
}

class AdminDateInput extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final VoidCallback onTap;
  final String? Function(String?)? validator;
  final String? hint;

  const AdminDateInput({
    super.key,
    required this.label,
    required this.controller,
    required this.onTap,
    this.validator,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      label: label,
      hint: hint,
      controller: controller,
      readOnly: true,
      onTap: onTap,
      validator: validator,
      suffixIcon: Icon(
        Icons.calendar_today_outlined,
        size: 18.sp,
        color: AppColors.mutedOf(context),
      ),
    );
  }
}

Future<void> showAdminCredentialsSheet(
  BuildContext context,
  AdminMutationResult result,
) async {
  if (!result.hasCredentials) return;
  final l10n = AppLocalizations.of(context)!;
  final text = _localizedCredentialsShareText(l10n, result);
  await guardAdminBottomSheet(
    () => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceOf(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetContext) {
        final l10n = AppLocalizations.of(sheetContext)!;
        return SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: AppColors.borderOf(sheetContext),
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  l10n.translate('admin_credentials_title'),
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.inkOf(sheetContext),
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  l10n.translate('admin_credentials_once'),
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColors.mutedOf(sheetContext),
                  ),
                ),
                SizedBox(height: 14.h),
                for (final credential in result.credentials)
                  if (!credential.isEmpty) ...[
                    if (credential.title.trim().isNotEmpty) ...[
                      Text(
                        _localizedCredentialTitle(
                          l10n,
                          credential.title.trim(),
                        ),
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.inkOf(sheetContext),
                        ),
                      ),
                      SizedBox(height: 6.h),
                    ],
                    Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: Theme.of(sheetContext).scaffoldBackgroundColor,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: AppColors.borderOf(sheetContext),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final entry in credential.fields.entries)
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 2.h),
                              child: Text(
                                '${_localizedCredentialField(l10n, entry.key)}: ${entry.value}',
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  color: AppColors.inkOf(sheetContext),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    SizedBox(height: 10.h),
                  ],
                CustomButton(
                  text: l10n.translate('admin_copy_credentials'),
                  icon: Icons.copy_rounded,
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: text));
                    if (sheetContext.mounted) {
                      showAdminSnack(
                        sheetContext,
                        l10n.translate('copied_to_clipboard'),
                      );
                    }
                  },
                ),
                SizedBox(height: 8.h),
                CustomButton(
                  text: l10n.translate('admin_share_credentials'),
                  icon: Icons.share_outlined,
                  isOutlined: true,
                  onPressed: () async {
                    var shared = false;
                    try {
                      shared = await launchUrl(
                        Uri(scheme: 'sms', queryParameters: {'body': text}),
                      );
                    } catch (_) {
                      shared = false;
                    }
                    if (!shared) {
                      await Clipboard.setData(ClipboardData(text: text));
                      if (sheetContext.mounted) {
                        showAdminSnack(
                          sheetContext,
                          l10n.translate('admin_share_unavailable'),
                        );
                      }
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

String _humanize(String key) {
  final spaced = key.replaceAll('_', ' ').trim();
  if (spaced.isEmpty) return key;
  return spaced
      .split(RegExp(r'\s+'))
      .map(
        (part) => part.isEmpty
            ? part
            : '${part[0].toUpperCase()}${part.substring(1)}',
      )
      .join(' ');
}

String _localizedCredentialTitle(AppLocalizations l10n, String title) {
  switch (title.trim().toLowerCase()) {
    case 'student':
      return l10n.translate('credential_student');
    case 'parent':
      return l10n.translate('parent');
    case 'teacher':
      return l10n.translate('role_teacher');
    case 'employee':
      return l10n.translate('admin_employee');
    default:
      return title;
  }
}

String _localizedCredentialField(AppLocalizations l10n, String key) {
  switch (key.trim().toLowerCase()) {
    case 'student_id':
      return l10n.translate('admin_student_id');
    case 'parent_id':
      return l10n.translate('parent_id');
    case 'name':
      return l10n.translate('name');
    case 'email':
    case 'ইমেইল':
      return l10n.translate('email');
    case 'password':
    case 'পাসওয়ার্ড':
      return l10n.translate('password');
    case 'phone':
    case 'parent_phone':
      return l10n.translate('phone');
    case 'message':
      return l10n.translate('admin_notice_message');
    case 'username':
    case 'login':
      return l10n.translate('login');
    default:
      return _humanize(key);
  }
}

String _localizedCredentialsShareText(
  AppLocalizations l10n,
  AdminMutationResult result,
) {
  return result.credentials
      .where((item) => !item.isEmpty)
      .map((item) {
        final lines = <String>[];
        final title = item.title.trim();
        if (title.isNotEmpty) {
          lines.add(_localizedCredentialTitle(l10n, title));
        }
        for (final entry in item.fields.entries) {
          lines.add(
            '${_localizedCredentialField(l10n, entry.key)}: ${entry.value}',
          );
        }
        return lines.join('\n');
      })
      .join('\n\n');
}
