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
import '../../../../shared/widgets/app_dialog_shell.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/modern_alert.dart';
import '../../../admin/presentation/widgets/admin_form_widgets.dart';
import '../../../admin/providers/admin_session_provider.dart';
import '../../data/models/parent_models.dart';
import '../../utils/login_validators.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  UserRole _selectedRole = UserRole.parent;

  /// The second login tab covers teachers, admins, accountants, and staff.
  bool get _isStaffTab => _selectedRole != UserRole.parent;
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _serverFieldError(AuthProvider provider, List<String> fields) {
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
      _phoneController.clear();
      _emailController.clear();
      _passwordController.clear();
    });
  }

  Future<void> _handleLogin() async {
    final authProvider = context.read<AuthProvider>();
    if (authProvider.isLoading) return;
    authProvider.clearError();
    if (!_formKey.currentState!.validate()) return;

    if (_selectedRole == UserRole.parent) {
      await _handleParentLogin(authProvider);
      return;
    }

    final success = await authProvider.loginAsTeacherOrAdmin(
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;
    await _handleLoginResult(success, authProvider);
  }

  Future<void> _handleParentLogin(AuthProvider authProvider) async {
    final phone = _phoneController.text.trim();
    final password = _passwordController.text;

    var success = await authProvider.loginAsParent(
      phone: phone,
      password: password,
    );
    if (!mounted) return;

    while (!success && authProvider.parentLoginAccounts.isNotEmpty) {
      final account = await _showParentAccountPicker(
        List<ParentLoginAccount>.of(authProvider.parentLoginAccounts),
      );
      if (!mounted) return;
      if (account == null) {
        authProvider.clearParentLoginAccounts();
        return;
      }

      success = await authProvider.loginAsParent(
        phone: phone,
        password: password,
        parentId: account.parentId,
      );
      if (!mounted) return;
    }

    await _handleLoginResult(success, authProvider);
  }

  Future<void> _handleLoginResult(
    bool success,
    AuthProvider authProvider,
  ) async {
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
      return;
    }

    final fields = _isStaffTab
        ? const ['email', 'login', 'password']
        : const ['phone', 'parent_id', 'password'];
    final hasFieldErrors = authProvider.fieldErrors.keys.any(fields.contains);
    if (hasFieldErrors) {
      setState(() {});
      _formKey.currentState?.validate();
      return;
    }

    final errorMessage = authProvider.errorMessage;
    if (errorMessage == null || errorMessage.isEmpty) return;

    final l10n = AppLocalizations.of(context)!;
    ModernAlert.show(
      context: context,
      type: AlertType.error,
      title: l10n.translate('login_failed'),
      message: _isStaffTab
          ? localizeAdminError(context, errorMessage)
          : localizeUiMessage(context, errorMessage),
      confirmText: l10n.translate('ok'),
    );
  }

  Future<ParentLoginAccount?> _showParentAccountPicker(
    List<ParentLoginAccount> accounts,
  ) {
    final l10n = AppLocalizations.of(context)!;
    return showGeneralDialog<ParentLoginAccount>(
      context: context,
      barrierDismissible: true,
      barrierLabel: l10n.translate('choose_parent_account'),
      barrierColor: Colors.black.withValues(alpha: 0.5),
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, animation1, animation2) => const SizedBox.shrink(),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOut),
            ),
            child: _ParentAccountPickerDialog(accounts: accounts),
          ),
        );
      },
    );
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
                SizedBox(height: 0.h),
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
                _roleSelector(localizations, enabled: !authProvider.isLoading),
                SizedBox(height: 24.h),
                if (_selectedRole == UserRole.parent) ...[
                  CustomTextField(
                    controller: _phoneController,
                    label: localizations.translate('phone_number'),
                    hint: localizations.translate('enter_phone'),
                    prefixIcon: Icon(Icons.phone_outlined, size: 22.sp),
                    keyboardType: TextInputType.phone,
                    maxLength: 20,
                    enabled: !authProvider.isLoading,
                    onInfoPressed: () => _showFieldInfo(
                      title: localizations.translate('phone_number'),
                      message: localizations.translate('parent_phone_help'),
                      confirmText: localizations.translate('ok'),
                    ),
                    validator: (value) =>
                        _serverFieldError(authProvider, const [
                          'phone',
                          'parent_id',
                        ]) ??
                        LoginValidators.phone(value, localizations),
                  ),
                ] else
                  CustomTextField(
                    controller: _emailController,
                    label: localizations.translate('email'),
                    hint: localizations.translate('enter_email'),
                    prefixIcon: Icon(Icons.email_outlined, size: 22.sp),
                    keyboardType: TextInputType.emailAddress,
                    enabled: !authProvider.isLoading,
                    validator: (value) =>
                        _serverFieldError(authProvider, const [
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
                  enabled: !authProvider.isLoading,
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
                    onPressed: authProvider.isLoading
                        ? null
                        : () {
                            setState(
                              () => _isPasswordVisible = !_isPasswordVisible,
                            );
                          },
                  ),
                  validator: (value) =>
                      _serverFieldError(authProvider, const ['password']) ??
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

  Widget _roleSelector(
    AppLocalizations localizations, {
    required bool enabled,
  }) {
    return Row(
      children: [
        Expanded(
          child: _roleCard(
            role: UserRole.parent,
            label: localizations.translate('role_parent'),
            icon: Icons.family_restroom_outlined,
            enabled: enabled,
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: _roleCard(
            role: UserRole.teacher,
            label: localizations.translate('role_teacher_admin'),
            icon: Icons.school_outlined,
            enabled: enabled,
          ),
        ),
      ],
    );
  }

  Widget _roleCard({
    required UserRole role,
    required String label,
    required IconData icon,
    required bool enabled,
  }) {
    final selected = role == UserRole.parent
        ? _selectedRole == UserRole.parent
        : _isStaffTab;
    return Material(
      color: selected ? AppColors.lightSage : AppColors.surfaceOf(context),
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: enabled ? () => _switchRole(role) : null,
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

class _ParentAccountPickerDialog extends StatelessWidget {
  final List<ParentLoginAccount> accounts;

  const _ParentAccountPickerDialog({required this.accounts});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppDialogShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppDialogIcon(icon: Icons.school_outlined, color: AppColors.primary),
          SizedBox(height: 16.h),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppDialogTitle(l10n.translate('choose_parent_account')),
                  SizedBox(height: 8.h),
                  AppDialogMessage(
                    l10n.translate('choose_parent_account_message'),
                  ),
                  SizedBox(height: 16.h),
                  for (var i = 0; i < accounts.length; i++) ...[
                    if (i > 0) SizedBox(height: 10.h),
                    _accountTile(context, l10n, accounts[i]),
                  ],
                ],
              ),
            ),
          ),
          SizedBox(height: 20.h),
          CustomButton(
            text: l10n.translate('cancel'),
            isOutlined: true,
            height: 48.h,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  Widget _accountTile(
    BuildContext context,
    AppLocalizations l10n,
    ParentLoginAccount account,
  ) {
    final school = account.school.trim().isEmpty
        ? l10n.translate('unknown_school')
        : account.school.trim();
    final students = account.students.join(', ');
    return Material(
      color: AppColors.surfaceOf(context),
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(12.r),
        onTap: () => Navigator.of(context).pop(account),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: AppColors.borderOf(context)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.school_outlined,
                size: 22.sp,
                color: AppColors.primary,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      school,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.inkOf(context),
                      ),
                    ),
                    if (students.isNotEmpty) ...[
                      SizedBox(height: 3.h),
                      Text(
                        students,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: AppColors.mutedOf(context),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Icon(
                Icons.chevron_right_rounded,
                size: 22.sp,
                color: AppColors.mutedOf(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
