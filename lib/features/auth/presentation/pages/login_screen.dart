import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/constants/user_role.dart';
import '../../../../app/router/app_router.dart';
import '../../../../app/theme/providers/auth_provider.dart';
import '../../../../core/constants/app_links.dart';
import '../../../../core/providers/notification_permission_provider.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/localization/ui_message_localizer.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/modern_alert.dart';
import '../../../admin/providers/admin_session_provider.dart';
import '../../../admin/presentation/widgets/admin_form_widgets.dart';
import '../../utils/login_validators.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _parentIdController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  UserRole _selectedRole = UserRole.parent;

  /// The second login tab covers teachers, admins, accountants, and staff.
  bool get _isStaffTab => _selectedRole != UserRole.parent;
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _parentIdController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _adminFieldError(AuthProvider provider, List<String> fields) {
    if (!_isStaffTab) return null;
    for (final field in fields) {
      final errors = provider.fieldErrors[field];
      if (errors != null && errors.isNotEmpty) return errors.first;
    }
    return null;
  }

  void _switchRole(UserRole role) {
    if (_selectedRole == role) return;
    setState(() {
      _selectedRole = role;
      _formKey.currentState?.reset();
      _parentIdController.clear();
      _emailController.clear();
      _passwordController.clear();
    });
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    authProvider.clearError();

    final success = _selectedRole == UserRole.parent
        ? await authProvider.loginAsParent(
            parentId: _parentIdController.text,
            password: _passwordController.text,
          )
        : await authProvider.loginAsTeacherOrAdmin(
            email: _emailController.text,
            password: _passwordController.text,
          );

    if (!mounted) return;

    if (success) {
      NotificationPermissionProvider? notificationPermissionProvider;
      try {
        notificationPermissionProvider = context
            .read<NotificationPermissionProvider>();
      } on ProviderNotFoundException {
        notificationPermissionProvider = null;
      }
      if (authProvider.isAdmin) {
        final adminSession = context.read<AdminSessionProvider>();
        await adminSession.restoreCachedSession();
        unawaited(adminSession.syncDeviceToken());
        if (!mounted) return;
        context.go(AppRouter.admin);
      } else {
        context.go(AppRouter.dashboard);
      }
      if (notificationPermissionProvider != null) {
        unawaited(
          notificationPermissionProvider.maybeRequestInitialPermission(),
        );
      }
    } else if (_isStaffTab &&
        authProvider.fieldErrors.keys.any(
          (field) => const ['email', 'login', 'password'].contains(field),
        )) {
      setState(() {});
      _formKey.currentState?.validate();
    } else if (authProvider.errorMessage != null) {
      final l10n = AppLocalizations.of(context)!;
      ModernAlert.show(
        context: context,
        type: AlertType.error,
        title: l10n.translate('login_failed'),
        message: _isStaffTab
            ? localizeAdminError(context, authProvider.errorMessage)
            : localizeUiMessage(context, authProvider.errorMessage),
        confirmText: l10n.translate('ok'),
      );
    }
  }

  void _showFieldInfo({
    required String title,
    required String message,
    required String confirmText,
  }) {
    ModernAlert.show(
      context: context,
      type: AlertType.info,
      title: title,
      message: message,
      confirmText: confirmText,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(24.w, 28.h, 24.w, 24.h),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Image.asset(
                  'assets/images/main_logo.png',
                  width: 64.w,
                  height: 64.w,
                ),
                SizedBox(height: 16.h),
                Text(
                  localizations.translate('welcome_back'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkOf(context),
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  localizations.translate('sign_in_to_continue'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15.sp,
                    color: AppColors.mutedOf(context),
                  ),
                ),
                SizedBox(height: 28.h),
                _roleSelector(localizations),
                SizedBox(height: 24.h),
                if (_selectedRole == UserRole.parent) ...[
                  CustomTextField(
                    controller: _parentIdController,
                    label: localizations.translate('parent_id'),
                    hint: localizations.translate('enter_parent_id'),
                    prefixIcon: Icon(Icons.badge_outlined, size: 22.sp),
                    onInfoPressed: () => _showFieldInfo(
                      title: localizations.translate('parent_id'),
                      message: localizations.translate('parent_id_help'),
                      confirmText: localizations.translate('ok'),
                    ),
                    validator: (value) =>
                        LoginValidators.parentId(value, localizations),
                  ),
                ] else
                  CustomTextField(
                    controller: _emailController,
                    label: localizations.translate('email'),
                    hint: localizations.translate('enter_email'),
                    prefixIcon: Icon(Icons.email_outlined, size: 22.sp),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) =>
                        _adminFieldError(authProvider, const [
                          'email',
                          'login',
                        ]) ??
                        LoginValidators.email(value, localizations),
                  ),
                SizedBox(height: 16.h),
                CustomTextField(
                  controller: _passwordController,
                  label: localizations.translate('password'),
                  hint: localizations.translate('enter_password'),
                  prefixIcon: Icon(Icons.lock_outline, size: 22.sp),
                  obscureText: !_isPasswordVisible,
                  maxLength: _isStaffTab ? null : 10,
                  onInfoPressed: () => _showFieldInfo(
                    title: localizations.translate('password'),
                    message: localizations.translate('forgot_password_help'),
                    confirmText: localizations.translate('ok'),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isPasswordVisible
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () {
                      setState(() => _isPasswordVisible = !_isPasswordVisible);
                    },
                  ),
                  validator: (value) =>
                      (_isStaffTab
                          ? _adminFieldError(authProvider, const ['password'])
                          : null) ??
                      LoginValidators.password(
                        value,
                        _isStaffTab ? UserRole.admin : _selectedRole,
                        localizations,
                      ),
                ),
                SizedBox(height: 4.h),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => _showFieldInfo(
                      title: localizations.translate('forgot_password'),
                      message: localizations.translate('forgot_password_help'),
                      confirmText: localizations.translate('ok'),
                    ),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: 4.w,
                        vertical: 8.h,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(localizations.translate('forgot_password')),
                  ),
                ),
                SizedBox(height: 20.h),
                CustomButton(
                  text: localizations.translate('sign_in'),
                  onPressed: _handleLogin,
                  isLoading: authProvider.isLoading,
                ),
                SizedBox(height: 16.h),
                _consent(localizations),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _roleSelector(AppLocalizations localizations) {
    return Row(
      children: [
        Expanded(
          child: _roleCard(
            role: UserRole.parent,
            label: localizations.translate('role_parent'),
            icon: Icons.family_restroom_outlined,
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: _roleCard(
            role: UserRole.teacher,
            label: localizations.translate('role_teacher_admin'),
            icon: Icons.school_outlined,
          ),
        ),
      ],
    );
  }

  Widget _roleCard({
    required UserRole role,
    required String label,
    required IconData icon,
  }) {
    final selected = role == UserRole.parent
        ? _selectedRole == UserRole.parent
        : _isStaffTab;
    return Material(
      color: selected ? AppColors.lightSage : AppColors.surfaceOf(context),
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: () => _switchRole(role),
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          height: 48.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18.sp,
                color: selected
                    ? AppColors.primary
                    : AppColors.mutedOf(context),
              ),
              SizedBox(width: 5.w),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: selected
                        ? AppColors.primary
                        : AppColors.inkOf(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _consent(AppLocalizations localizations) {
    final muted = AppColors.mutedOf(context);
    Widget link(String text, String url) => InkWell(
      onTap: () =>
          launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13.sp,
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
          decoration: TextDecoration.underline,
        ),
      ),
    );

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          localizations.translate('agree_prefix'),
          style: TextStyle(fontSize: 13.sp, color: muted),
        ),
        link(localizations.translate('terms_conditions'), AppLinks.termsUrl),
        Text(
          localizations.translate('and_word'),
          style: TextStyle(fontSize: 13.sp, color: muted),
        ),
        link(
          localizations.translate('privacy_policy'),
          AppLinks.privacyPolicyUrl,
        ),
      ],
    );
  }
}
