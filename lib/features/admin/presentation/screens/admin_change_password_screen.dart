import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../providers/admin_session_provider.dart';
import '../widgets/admin_form_widgets.dart';

class AdminChangePasswordScreen extends StatefulWidget {
  const AdminChangePasswordScreen({super.key});

  @override
  State<AdminChangePasswordScreen> createState() =>
      _AdminChangePasswordScreenState();
}

class _AdminChangePasswordScreenState extends State<AdminChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _saving = false;
  bool _forbidden = false;
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  String? _forbiddenMessage;
  Map<String, List<String>> _fieldErrors = const {};

  @override
  void dispose() {
    _currentController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  String? _serverError(String field) {
    final errors = _fieldErrors[field];
    if (errors == null || errors.isEmpty) return null;
    return errors.first;
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _fieldErrors = const {});
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);
    try {
      final message = await context.read<AdminSessionProvider>().changePassword(
        currentPassword: _currentController.text,
        password: _passwordController.text,
        passwordConfirmation: _confirmController.text,
      );
      if (!mounted) return;
      showAdminSnack(
        context,
        message?.trim().isNotEmpty == true
            ? message!.trim()
            : l10n.translate('password_updated'),
      );
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _fieldErrors = error.fieldErrors;
        if (error.isForbidden) {
          _forbidden = true;
          _forbiddenMessage = error.message;
        }
      });
      _formKey.currentState?.validate();
      if (error.fieldErrors.isEmpty && !error.isForbidden) {
        showAdminSnack(context, localizeAdminError(context, error.message));
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      showAdminSnack(context, l10n.translate('admin_unexpected_error'));
    }
  }

  Widget _visibilityButton(bool obscure, VoidCallback onPressed) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(
        obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        color: AppColors.mutedOf(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(title: l10n.translate('change_password')),
          Expanded(
            child: _forbidden
                ? ErrorState(
                    message:
                        _forbiddenMessage ??
                        l10n.translate('admin_permission_denied'),
                    icon: Icons.lock_outline_rounded,
                  )
                : ListView(
                    padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                    children: [
                      Form(
                        key: _formKey,
                        child: AdminFormCard(
                          children: [
                            CustomTextField(
                              label: l10n.translate('admin_current_password'),
                              hint: l10n.translate(
                                'admin_current_password_hint',
                              ),
                              controller: _currentController,
                              obscureText: _obscureCurrent,
                              suffixIcon: _visibilityButton(
                                _obscureCurrent,
                                () => setState(
                                  () => _obscureCurrent = !_obscureCurrent,
                                ),
                              ),
                              validator: (value) {
                                final server = _serverError('current_password');
                                if (server != null) return server;
                                if ((value ?? '').isEmpty) {
                                  return l10n.translate(
                                    'admin_current_password_required',
                                  );
                                }
                                return null;
                              },
                            ),
                            SizedBox(height: 16.h),
                            CustomTextField(
                              label: l10n.translate('new_password'),
                              hint: l10n.translate('new_password_hint'),
                              controller: _passwordController,
                              obscureText: _obscureNew,
                              suffixIcon: _visibilityButton(
                                _obscureNew,
                                () =>
                                    setState(() => _obscureNew = !_obscureNew),
                              ),
                              validator: (value) {
                                final server = _serverError('password');
                                if (server != null) return server;
                                final password = value ?? '';
                                if (password.isEmpty) {
                                  return l10n.translate(
                                    'admin_new_password_required',
                                  );
                                }
                                if (password == _currentController.text) {
                                  return l10n.translate(
                                    'admin_password_must_differ',
                                  );
                                }
                                return null;
                              },
                            ),
                            SizedBox(height: 16.h),
                            CustomTextField(
                              label: l10n.translate('confirm_password'),
                              hint: l10n.translate('confirm_password_hint'),
                              controller: _confirmController,
                              obscureText: _obscureConfirm,
                              suffixIcon: _visibilityButton(
                                _obscureConfirm,
                                () => setState(
                                  () => _obscureConfirm = !_obscureConfirm,
                                ),
                              ),
                              validator: (value) {
                                final server = _serverError(
                                  'password_confirmation',
                                );
                                if (server != null) return server;
                                if ((value ?? '') != _passwordController.text) {
                                  return l10n.translate(
                                    'admin_password_mismatch',
                                  );
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 20.h),
                      CustomButton(
                        text: l10n.translate('save'),
                        isLoading: _saving,
                        onPressed: _save,
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
