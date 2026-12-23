import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../app/providers/language_provider.dart';
import '../../../../app/theme/providers/auth_provider.dart';
import '../../../../app/theme/providers/theme_provider.dart';
import '../../../../core/services/logout_service.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/localization/ui_message_localizer.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/utils/image_url_helper.dart';
import '../../../../shared/widgets/animated_dialog.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../../../shared/widgets/school_logo.dart';
import '../../../teachers/provider/teachers_provider.dart';
import '../../providers/profile_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _waitingForProfileLoad = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final auth = context.read<AuthProvider>();
      final profile = context.read<ProfileProvider>();
      final teachers = context.read<TeachersProvider>();
      if (auth.isParent) {
        try {
          if (profile.parentProfile == null && !profile.isLoading) {
            await profile.fetchProfile(ProfileType.parent);
          }
          if (!teachers.hasSucceeded &&
              !teachers.isLoading &&
              !teachers.isForbidden) {
            teachers.fetchTeachers(refresh: true);
          }
        } finally {
          if (mounted) setState(() => _waitingForProfileLoad = false);
        }
      } else if (auth.isTeacher) {
        try {
          if (profile.teacherProfile == null && !profile.isLoading) {
            await profile.fetchProfile(ProfileType.teacher);
          }
          if (!mounted) return;
          if (profile.teacherProfile?.school == null &&
              !teachers.hasSucceeded &&
              !teachers.isLoading &&
              !teachers.isForbidden) {
            teachers.fetchTeachers(refresh: true);
          }
        } finally {
          if (mounted) setState(() => _waitingForProfileLoad = false);
        }
      } else if (mounted) {
        setState(() => _waitingForProfileLoad = false);
      }
    });
  }

  Future<void> _handleLogout(BuildContext context) async {
    final localizations = AppLocalizations.of(context)!;
    final confirmed = await AnimatedDialog.show<bool>(
      context: context,
      title: localizations.translate('logout'),
      message: localizations.translate('are_you_sure_logout'),
      icon: Icons.logout_rounded,
      iconColor: AppColors.error,
      confirmText: localizations.translate('logout'),
      cancelText: localizations.translate('cancel'),
      isDestructive: true,
      confirmColor: AppColors.error,
      onConfirm: () => Navigator.of(context).pop(true),
      onCancel: () => Navigator.of(context).pop(false),
    );

    if (confirmed == true && context.mounted) {
      await LogoutService.logout(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final profile = context.watch<ProfileProvider>();
    final teachers = context.watch<TeachersProvider>();
    final user = auth.currentUser;
    final l10n = AppLocalizations.of(context)!;
    final language = context.watch<LanguageProvider>();
    final theme = context.watch<ThemeProvider>();
    final avatar = ImageUrlHelper.resolveAvatarUrl(user?.avatarUrl);
    final teacherSchool = teachers.teachers.isNotEmpty
        ? teachers.teachers.first.school
        : null;
    final school =
        (auth.isParent
            ? profile.parentProfile?.school
            : profile.teacherProfile?.school) ??
        teacherSchool;
    final logoUrl = school?.logo?.trim();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(
            title: l10n.translate('profile'),
            subtitle: l10n.translate('profile_subtitle'),
            showBackButton: false,
            titleLeading: logoUrl != null && logoUrl.isNotEmpty
                ? SchoolLogo(logoUrl: logoUrl, size: 30)
                : null,
          ),
          Expanded(
            child:
                ((auth.isTeacher &&
                        profile.teacherProfile == null &&
                        (_waitingForProfileLoad || profile.isLoading)) ||
                    (auth.isParent &&
                        profile.parentProfile == null &&
                        (_waitingForProfileLoad || profile.isLoading)))
                ? LoadingShimmer.alignedList(itemCount: 4, itemHeight: 72)
                : ListView(
                    padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 32.h),
                    children: [
                      Material(
                        color: AppColors.surfaceOf(context),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20.r),
                          side: BorderSide(color: AppColors.borderOf(context)),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => context.push('/profile/details'),
                          child: Padding(
                            padding: EdgeInsets.all(16.w),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 30.r,
                                  backgroundColor:
                                      Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? AppColors.borderDark
                                      : AppColors.lightSage,
                                  backgroundImage: avatar.isNotEmpty
                                      ? CachedNetworkImageProvider(avatar)
                                      : null,
                                  child: avatar.isEmpty
                                      ? Text(
                                          (user?.name.isNotEmpty ?? false)
                                              ? user!.name[0].toUpperCase()
                                              : '?',
                                          style: TextStyle(
                                            color: AppColors.primary,
                                            fontSize: 22.sp,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        )
                                      : null,
                                ),
                                SizedBox(width: 14.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        (user?.name.trim().isNotEmpty ?? false)
                                            ? localizeFallbackName(
                                                context,
                                                user!.name,
                                              )
                                            : l10n.translate('not_available'),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 19.sp,
                                          fontWeight: FontWeight.w700,
                                          height: 1.2,
                                          color: AppColors.inkOf(context),
                                        ),
                                      ),
                                      if (user?.email != null &&
                                          user!.email!.trim().isNotEmpty) ...[
                                        SizedBox(height: 4.h),
                                        Text(
                                          user.email!.trim(),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 13.sp,
                                            color: AppColors.mutedOf(context),
                                          ),
                                        ),
                                      ],
                                      SizedBox(height: 8.h),
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 8.w,
                                          vertical: 3.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary.withValues(
                                            alpha: 0.10,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            999.r,
                                          ),
                                        ),
                                        child: Text(
                                          auth.isTeacher
                                              ? l10n.translate('role_teacher')
                                              : l10n.translate('role_parent'),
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
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                Container(
                                  width: 32.w,
                                  height: 32.w,
                                  decoration: BoxDecoration(
                                    color: AppColors.lightSage.withValues(
                                      alpha:
                                          Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? 0.12
                                          : 0.8,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.chevron_right_rounded,
                                    size: 18.sp,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 18.h),
                      AppSectionHeader(title: l10n.translate('account')),
                      _group(context, [
                        AppListRow(
                          icon: Icons.person_outline,
                          title: l10n.translate('personal_information'),
                          onTap: () => context.push('/profile/details'),
                        ),
                        AppListRow(
                          icon: Icons.lock_outline,
                          title: l10n.translate('change_password'),
                          onTap: () =>
                              context.push('/profile/details/change-password'),
                        ),
                      ]),
                      SizedBox(height: 18.h),
                      AppSectionHeader(title: l10n.translate('preferences')),
                      _group(context, [
                        AppListRow(
                          icon: Icons.language,
                          title: l10n.translate('language'),
                          subtitle: language.currentLocale.languageCode == 'bn'
                              ? 'বাংলা'
                              : 'English',
                          onTap: language.toggleLanguage,
                        ),
                        AppListRow(
                          icon: Icons.dark_mode_outlined,
                          title: l10n.translate('dark_mode'),
                          trailing: Switch(
                            value: theme.themeMode == ThemeMode.dark,
                            onChanged: (_) => theme.toggleTheme(),
                          ),
                        ),
                        AppListRow(
                          icon: Icons.settings_outlined,
                          title: l10n.translate('settings'),
                          onTap: () => context.push('/settings'),
                        ),
                        AppListRow(
                          icon: Icons.support_agent_outlined,
                          title: l10n.translate('contact_us'),
                          onTap: () => context.push('/settings/contact-us'),
                        ),
                      ]),
                      if (auth.isParent && teachers.canShowParentDirectory) ...[
                        SizedBox(height: 18.h),
                        _group(context, [
                          AppListRow(
                            icon: Icons.school_outlined,
                            title: l10n.translate('teachers_directory'),
                            onTap: () => context.push('/teachers'),
                          ),
                        ]),
                      ],
                      if (auth.isTeacher) ...[
                        SizedBox(height: 18.h),
                        _group(context, [
                          AppListRow(
                            icon: Icons.groups_outlined,
                            title: l10n.translate('teachers_directory'),
                            onTap: () => context.push('/teachers'),
                          ),
                          AppListRow(
                            icon: Icons.family_restroom_outlined,
                            title: l10n.translate('parents_directory'),
                            onTap: () => context.push('/parents'),
                          ),
                        ]),
                      ],
                      SizedBox(height: 18.h),
                      _group(context, [
                        AppListRow(
                          icon: Icons.logout_rounded,
                          title: l10n.translate('logout'),
                          iconColor: AppColors.error,
                          trailing: const SizedBox.shrink(),
                          onTap: () => _handleLogout(context),
                        ),
                      ]),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _group(BuildContext context, List<Widget> children) {
    return AppGroupedCard(children: children);
  }
}
