import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/utils/image_url_helper.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../../../shared/widgets/school_logo.dart';
import '../../models/admin_profile.dart';
import '../../providers/admin_session_provider.dart';
import '../../utils/admin_role_label.dart';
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
    final session = context.watch<AdminSessionProvider>().session;
    final school = session?.school;
    final logoUrl = school?.logoUrl?.trim();
    final profileName = _profile?.name.trim() ?? '';
    final displayName = profileName.isNotEmpty
        ? profileName
        : (session?.user.name.trim() ?? '');
    final profileEmail = _profile?.email?.trim() ?? '';
    final displayEmail = profileEmail.isNotEmpty
        ? profileEmail
        : (session?.user.email?.trim() ?? '');
    final avatarUrl = ImageUrlHelper.resolveAvatarUrl(
      _profile?.avatarUrl ?? session?.user.avatarUrl,
    );

    Widget body;
    if (_loading) {
      body = ListView(
        padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 32.h),
        children: [
          LoadingShimmer(
            height: 96.h,
            width: double.infinity,
            borderRadius: BorderRadius.circular(20.r),
          ),
          SizedBox(height: 18.h),
          LoadingShimmer(
            height: 14.h,
            width: 110.w,
            borderRadius: BorderRadius.circular(6.r),
          ),
          SizedBox(height: 10.h),
          LoadingShimmer(
            height: 196.h,
            width: double.infinity,
            borderRadius: BorderRadius.circular(20.r),
          ),
          SizedBox(height: 20.h),
          LoadingShimmer(height: 52.h, width: double.infinity),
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
        padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 32.h),
        children: [
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.surfaceOf(context),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: AppColors.borderOf(context)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28.r,
                  backgroundColor:
                      Theme.of(context).brightness == Brightness.dark
                      ? AppColors.borderDark
                      : AppColors.lightSage,
                  backgroundImage: avatarUrl.isNotEmpty
                      ? CachedNetworkImageProvider(avatarUrl)
                      : null,
                  child: avatarUrl.isEmpty
                      ? Text(
                          displayName.isNotEmpty
                              ? displayName[0].toUpperCase()
                              : '?',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      : null,
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName.isNotEmpty
                            ? displayName
                            : l10n.translate('not_available'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                          color: AppColors.inkOf(context),
                        ),
                      ),
                      if (displayEmail.isNotEmpty) ...[
                        SizedBox(height: 4.h),
                        Text(
                          displayEmail,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: AppColors.mutedOf(context),
                          ),
                        ),
                      ],
                      if (session != null) ...[
                        SizedBox(height: 8.h),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 3.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(999.r),
                          ),
                          child: Text(
                            adminRoleLabel(l10n, session),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 14.h),
          AppSectionHeader(title: l10n.translate('account')),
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
            icon: Icons.check_rounded,
            isLoading: _saving,
            height: 50.h,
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
            subtitle: displayName.trim().isEmpty ? null : displayName.trim(),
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
