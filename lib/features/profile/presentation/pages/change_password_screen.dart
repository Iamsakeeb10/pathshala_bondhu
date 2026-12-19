import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../app/theme/providers/auth_provider.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../../../shared/widgets/modern_alert.dart';
import '../../providers/profile_provider.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<ProfileProvider>();
    final auth = context.read<AuthProvider>();
    final l10n = AppLocalizations.of(context)!;

    final data = {
      'password': _passwordController.text,
      'password_confirmation': _confirmPasswordController.text,
    };

    bool success = false;
    if (auth.isParent) {
      success = await provider.updateParentProfile(data);
    } else if (auth.isTeacher) {
      success = await provider.updateTeacherProfile(data);
    }

    if (success && mounted) {
      context.pop();
      ModernAlert.show(
        context: context,
        type: AlertType.success,
        title: l10n.translate('success'),
        message: l10n.translate('password_updated'),
        confirmText: l10n.translate('ok'),
      );
    } else if (mounted && provider.errorMessage != null) {
      ModernAlert.show(
        context: context,
        type: AlertType.error,
        title: l10n.translate('error'),
        message: provider.errorMessage!,
        confirmText: l10n.translate('ok'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(
            title: l10n.translate('change_password'),
            showBackButton: true,
          ),
          Expanded(
            child: Consumer<ProfileProvider>(
              builder: (context, provider, child) {
                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    16.w,
                    16.h,
                    16.w,
                    16.h + MediaQuery.of(context).viewInsets.bottom,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSecurityInfo(l10n),
                        SizedBox(height: 24.h),
                        CustomTextField(
                          controller: _passwordController,
                          label: l10n.translate('new_password'),
                          hint:
                              '${l10n.translate('enter_value')} ${l10n.translate('new_password')}',
                          prefixIcon: Icon(
                            Icons.lock_outline,
                            size: 22.sp,
                            color: AppColors.primary,
                          ),
                          obscureText: _obscurePassword,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_rounded
                                  : Icons.visibility_rounded,
                              color: AppColors.mutedOf(context),
                            ),
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                          ),
                          validator: (v) => (v?.length ?? 0) < 8
                              ? l10n.translate('password_min')
                              : null,
                        ),
                        SizedBox(height: 20.h),
                        CustomTextField(
                          controller: _confirmPasswordController,
                          label: l10n.translate('confirm_password'),
                          hint:
                              '${l10n.translate('enter_value')} ${l10n.translate('confirm_password')}',
                          prefixIcon: Icon(
                            Icons.lock_reset_rounded,
                            size: 22.sp,
                            color: AppColors.primary,
                          ),
                          obscureText: _obscureConfirm,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirm
                                  ? Icons.visibility_off_rounded
                                  : Icons.visibility_rounded,
                              color: AppColors.mutedOf(context),
                            ),
                            onPressed: () => setState(
                              () => _obscureConfirm = !_obscureConfirm,
                            ),
                          ),
                          validator: (val) {
                            if (val != _passwordController.text) {
                              return l10n.translate('passwords_do_not_match');
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 24.h),
                        _buildPasswordRequirements(l10n),
                        SizedBox(height: 32.h),
                        GradientButton(
                          text: l10n.translate('change_password'),
                          icon: Icons.check_circle_outline_rounded,
                          onPressed: _submit,
                          isLoading: provider.isLoading,
                        ),
                        SizedBox(height: 24.h),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityInfo(AppLocalizations l10n) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.surfaceDark
            : AppColors.lightSage,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Row(
        children: [
          Icon(Icons.security_rounded, color: AppColors.primary, size: 24.sp),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.translate('password_security'),
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkOf(context),
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  l10n.translate('password_security_hint'),
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.mutedOf(context),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordRequirements(AppLocalizations l10n) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.translate('password_requirements'),
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.inkOf(context),
            ),
          ),
          SizedBox(height: 8.h),
          _buildRequirement(l10n.translate('password_min')),
          _buildRequirement(l10n.translate('password_case')),
          _buildRequirement(l10n.translate('password_number')),
        ],
      ),
    );
  }

  Widget _buildRequirement(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 4.h),
      child: Row(
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 16.sp,
            color: AppColors.mutedOf(context),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.mutedOf(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
