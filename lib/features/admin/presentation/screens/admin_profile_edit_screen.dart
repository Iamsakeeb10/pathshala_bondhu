import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../../../shared/widgets/school_logo.dart';
import '../../models/admin_profile.dart';
import '../../providers/admin_session_provider.dart';
import '../widgets/admin_form_widgets.dart';

class AdminProfileEditScreen extends StatefulWidget {
  const AdminProfileEditScreen({super.key});

  @override
  State<AdminProfileEditScreen> createState() => _AdminProfileEditScreenState();
}

class _AdminProfileEditScreenState extends State<AdminProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();

  AdminProfile? _profile;
  bool _loading = true;
  bool _saving = false;
  bool _forbidden = false;
  String? _error;
  Map<String, List<String>> _fieldErrors = const {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
      _forbidden = false;
    });
    try {
      final profile = await context.read<AdminSessionProvider>().loadProfile();
      if (!mounted) return;
      final session = context.read<AdminSessionProvider>().session;
      setState(() {
        _profile = profile;
        _nameController.text = profile.name.isNotEmpty
            ? profile.name
            : (session?.user.name ?? '');
        _emailController.text = profile.email?.trim().isNotEmpty == true
            ? profile.email!.trim()
            : (session?.user.email ?? '');
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _forbidden = error.isForbidden;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = AppLocalizations.of(
          context,
        )!.translate('admin_unexpected_error');
      });
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _fieldErrors = const {});
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);
    try {
      await context.read<AdminSessionProvider>().updateProfile(
        name: _nameController.text,
        email: _emailController.text,
      );
      if (!mounted) return;
      showAdminSnack(context, l10n.translate('profile_updated'));
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _fieldErrors = error.fieldErrors;
        if (error.isForbidden) _forbidden = true;
      });
      _formKey.currentState?.validate();
      if (error.fieldErrors.isEmpty) {
        showAdminSnack(context, localizeAdminError(context, error.message));
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      showAdminSnack(context, l10n.translate('admin_unexpected_error'));
    }
  }

  String? _serverError(String field) {
    final errors = _fieldErrors[field];
    if (errors == null || errors.isEmpty) return null;
    return errors.first;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final school = context.watch<AdminSessionProvider>().session?.school;
    final logoUrl = school?.logoUrl?.trim();
    Widget body;
    if (_loading) {
      body = ListView(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
        children: [
          LoadingShimmer(height: 196.h, width: double.infinity),
          SizedBox(height: 20.h),
          LoadingShimmer(height: 48.h, width: double.infinity),
        ],
      );
    } else if (_forbidden) {
      body = ErrorState(
        message: _error ?? l10n.translate('admin_permission_denied'),
        icon: Icons.lock_outline_rounded,
      );
    } else if (_error != null && _profile == null) {
      body = ErrorState(
        message: localizeAdminError(context, _error!),
        onRetry: _load,
      );
    } else {
      body = ListView(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
        children: [
          Form(
            key: _formKey,
            child: AdminFormCard(
              children: [
                CustomTextField(
                  label: l10n.translate('name'),
                  controller: _nameController,
                  maxLength: 255,
                  validator: (value) {
                    final server = _serverError('name');
                    if (server != null) return server;
                    if ((value ?? '').trim().isEmpty) {
                      return l10n.translate('admin_name_required');
                    }
                    if ((value ?? '').trim().length > 255) {
                      return l10n.translate('admin_name_too_long');
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16.h),
                CustomTextField(
                  label: l10n.translate('email'),
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  maxLength: 255,
                  validator: (value) {
                    final server = _serverError('email');
                    if (server != null) return server;
                    final email = (value ?? '').trim();
                    if (email.isEmpty) {
                      return l10n.translate('admin_email_required');
                    }
                    if (!RegExp(
                      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                    ).hasMatch(email)) {
                      return l10n.translate('admin_email_invalid');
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
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(
            title: l10n.translate('edit_profile'),
            titleLeading: logoUrl != null && logoUrl.isNotEmpty
                ? SchoolLogo(logoUrl: logoUrl, size: 30)
                : null,
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}
