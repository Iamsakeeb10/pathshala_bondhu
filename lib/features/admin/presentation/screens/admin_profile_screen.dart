import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../app/providers/language_provider.dart';
import '../../../../app/theme/providers/theme_provider.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/services/logout_service.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/utils/image_url_helper.dart';
import '../../../../shared/widgets/animated_dialog.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/school_logo.dart';
import '../../../profile/presentation/pages/settings_screen.dart';
import '../../providers/admin_session_provider.dart';
import '../../utils/admin_role_label.dart';
import '../widgets/admin_drawer_scope.dart';
import '../widgets/admin_menu_button.dart';
import 'admin_change_password_screen.dart';
import 'admin_profile_edit_screen.dart';

class AdminProfileScreen extends StatefulWidget {
  const AdminProfileScreen({super.key});

  @override
  State<AdminProfileScreen> createState() => _AdminProfileScreenState();
}

class _AdminProfileScreenState extends State<AdminProfileScreen> {
  bool _profileAllowed = true;
  bool _checkedProfile = false;

  Future<void> _handleLogout(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await AnimatedDialog.show<bool>(
      context: context,
      title: l10n.translate('logout'),
      message: l10n.translate('are_you_sure_logout'),
      icon: Icons.logout_rounded,
      iconColor: AppColors.error,
      confirmText: l10n.translate('logout'),
      cancelText: l10n.translate('cancel'),
      isDestructive: true,
      confirmColor: AppColors.error,
      onConfirm: () => Navigator.of(context).pop(true),
      onCancel: () => Navigator.of(context).pop(false),
    );

    if (confirmed == true && context.mounted) {
      await LogoutService.logout(context);
    }
  }

  Future<void> _checkProfileAccess() async {
    if (_checkedProfile) return;
    _checkedProfile = true;
    try {
      await context.read<AdminSessionProvider>().loadProfile();
    } on ApiException catch (error) {
      if (error.isForbidden && mounted) {
        setState(() => _profileAllowed = false);
      }
    } catch (_) {
      // Other failures leave profile actions available so the user can retry.
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkProfileAccess());
  }

  Future<void> _open(Widget screen) async {
    await Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => screen));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminSessionProvider>();
    final session = admin.session;
    final school = session?.school;
    final user = session?.user;
    final l10n = AppLocalizations.of(context)!;
    final language = context.watch<LanguageProvider>();
    final theme = context.watch<ThemeProvider>();
    final name = user?.name.trim() ?? '';
    final avatar = ImageUrlHelper.resolveAvatarUrl(user?.avatarUrl);
    final logoUrl = school?.logoUrl?.trim();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(
            title: l10n.translate('profile'),
            showBackButton: false,
            leading: AdminDrawerScope.maybeOf(context) == null
                ? null
                : const AdminMenuButton(),
            titleLeading: logoUrl != null && logoUrl.isNotEmpty
                ? SchoolLogo(logoUrl: logoUrl, size: 30)
                : null,
          ),
          Expanded(
            child: ListView(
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
                    onTap: _profileAllowed
                        ? () => _open(const AdminProfileEditScreen())
                        : null,
                    child: Padding(
                      padding: EdgeInsets.all(16.w),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 30.r,
                            backgroundColor:
                                Theme.of(context).brightness == Brightness.dark
                                ? AppColors.borderDark
                                : AppColors.lightSage,
                            backgroundImage: avatar.isNotEmpty
                                ? CachedNetworkImageProvider(avatar)
                                : null,
                            child: avatar.isEmpty
                                ? Text(
                                    name.isNotEmpty
                                        ? name[0].toUpperCase()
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name.isNotEmpty
                                      ? name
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
                                    borderRadius: BorderRadius.circular(999.r),
                                  ),
                                  child: Text(
                                    session == null
                                        ? l10n.translate('role_admin')
                                        : adminRoleLabel(l10n, session),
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
                          if (_profileAllowed) ...[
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
                        ],
                      ),
                    ),
                  ),
                ),
                if (_profileAllowed) ...[
                  SizedBox(height: 18.h),
                  AppSectionHeader(title: l10n.translate('account')),
                  AppGroupedCard(
                    children: [
                      AppListRow(
                        icon: Icons.person_outline,
                        title: l10n.translate('edit_profile'),
                        onTap: () => _open(const AdminProfileEditScreen()),
                      ),
                      AppListRow(
                        icon: Icons.lock_outline,
                        title: l10n.translate('change_password'),
                        onTap: () => _open(const AdminChangePasswordScreen()),
                      ),
                    ],
                  ),
                ],
                SizedBox(height: 18.h),
                AppSectionHeader(title: l10n.translate('preferences')),
                AppGroupedCard(
                  children: [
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
                      onTap: () => _open(const SettingsScreen()),
                    ),
                  ],
                ),
                SizedBox(height: 18.h),
                AppGroupedCard(
                  children: [
                    AppListRow(
                      icon: Icons.logout_rounded,
                      title: l10n.translate('logout'),
                      iconColor: AppColors.error,
                      trailing: const SizedBox.shrink(),
                      onTap: () => _handleLogout(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
