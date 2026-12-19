import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';
import '../shared/widgets/app_link_text.dart';
import '../shared/widgets/app_password_field.dart';
import '../shared/widgets/app_primary_button.dart';
import '../shared/widgets/app_text_field.dart';
import '../shared/widgets/app_toggle_switch.dart';
import '../shared/widgets/auth_scaffold.dart';
import '../shared/widgets/brickbox_logo.dart';
import 'home_shell.dart';

/// Auth archetype: navy hero + white rounded form sheet.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _emailController = TextEditingController(text: 'demo@brickbox.app');
  final _passwordController = TextEditingController(text: 'password123');

  bool _rememberMe = true;
  bool _isSigningIn = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_isSigningIn) return;
    setState(() => _isSigningIn = true);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() => _isSigningIn = false);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const HomeShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      hero: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BrickboxLogo(),
            SizedBox(height: AppSpacing.md),
            Text(
              'HR Management',
              textAlign: TextAlign.center,
              style: AppTypography.headingMd.copyWith(color: Colors.white),
            ),
            SizedBox(height: AppSpacing.xs),
            Text(
              'Attendance, people and approvals in one place.',
              textAlign: TextAlign.center,
              style: AppTypography.calloutSm.copyWith(color: AppColors.primary2),
            ),
          ],
        ),
      ),
      sheet: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Welcome back',
              style: AppTypography.headingSm.copyWith(
                color: AppColors.headingInk,
              ),
            ),
            SizedBox(height: AppSpacing.xxs),
            Text(
              'Use your work email to sign in.',
              style: AppTypography.bodyLg.copyWith(color: AppColors.textSecondary),
            ),
            SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'Email',
              controller: _emailController,
              hintText: 'you@company.com',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
            ),
            SizedBox(height: AppSpacing.md),
            AppPasswordField(
              label: 'Password',
              controller: _passwordController,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onSubmitted: (_) => _signIn(),
            ),
            SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                AppToggleSwitch(
                  value: _rememberMe,
                  onChanged: (value) => setState(() => _rememberMe = value),
                ),
                SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    'Remember me',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.calloutSm.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                AppLinkText(
                  label: 'Forgot password?',
                  onTap: () {},
                ),
              ],
            ),
            SizedBox(height: AppSpacing.lg),
            AppPrimaryButton(
              label: 'Sign in',
              isLoading: _isSigningIn,
              onPressed: _signIn,
            ),
            SizedBox(height: AppSpacing.md),
            Center(
              child: AppInlineLinkText(
                prefix: "Don't have an account? ",
                linkLabel: 'Contact HR',
                onLinkTap: () {},
              ),
            ),
          ],
        ),
      ),
    );
  }
}
