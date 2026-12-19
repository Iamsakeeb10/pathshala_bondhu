import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/providers/language_provider.dart';
import '../../../../app/theme/providers/theme_provider.dart';
import '../../../../core/constants/app_links.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/custom_appbar.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final langProvider = context.watch<LanguageProvider>();
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(
            title: localizations.translate('settings'),
            showBackButton: true,
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.all(16.w),
              children: [
                AppSectionHeader(title: localizations.translate('appearance')),
                SizedBox(height: 8.h),
                _group(context, [
                  AppListRow(
                    icon: Icons.dark_mode_outlined,
                    title: localizations.translate('dark_mode'),
                    subtitle: themeProvider.isDarkMode
                        ? localizations.translate('dark_theme_enabled')
                        : localizations.translate('light_theme_enabled'),
                    trailing: Switch(
                      value: themeProvider.isDarkMode,
                      onChanged: (_) => themeProvider.toggleTheme(),
                    ),
                    onTap: themeProvider.toggleTheme,
                  ),
                ]),
                SizedBox(height: 16.h),
                AppSectionHeader(title: localizations.translate('language')),
                SizedBox(height: 8.h),
                _group(context, [
                  for (final locale in LanguageProvider.supportedLocales)
                    AppListRow(
                      icon: Icons.language_rounded,
                      title: LanguageProvider.getLanguageName(
                        locale.languageCode,
                      ),
                      trailing:
                          langProvider.currentLocale.languageCode ==
                              locale.languageCode
                          ? Icon(
                              Icons.check_circle,
                              color: AppColors.primary,
                              size: 22.sp,
                            )
                          : const SizedBox.shrink(),
                      onTap: () => langProvider.changeLanguage(locale),
                    ),
                ]),
                SizedBox(height: 16.h),
                AppSectionHeader(
                  title: localizations.translate('notifications'),
                ),
                SizedBox(height: 8.h),
                _group(context, [
                  AppListRow(
                    icon: Icons.notifications_outlined,
                    title: localizations.translate('notifications'),
                    subtitle: localizations.translate(
                      'manage_notification_settings',
                    ),
                    onTap: () => context.push('/notification-settings'),
                  ),
                ]),
                SizedBox(height: 16.h),
                AppSectionHeader(title: localizations.translate('about')),
                SizedBox(height: 8.h),
                _group(context, [
                  AppListRow(
                    icon: Icons.info_outline_rounded,
                    title: localizations.translate('app_version'),
                    subtitle: '1.0.0',
                    trailing: const SizedBox.shrink(),
                  ),
                  AppListRow(
                    icon: Icons.support_agent_outlined,
                    title: localizations.translate('contact_us'),
                    onTap: () => context.push('/settings/contact-us'),
                  ),
                  AppListRow(
                    icon: Icons.privacy_tip_outlined,
                    title: localizations.translate('privacy_policy'),
                    onTap: () => context.push('/settings/privacy-policy'),
                  ),
                  AppListRow(
                    icon: Icons.description_outlined,
                    title: localizations.translate('terms_conditions'),
                    onTap: () => context.push('/settings/terms-conditions'),
                  ),
                ]),
                SizedBox(height: 16.h),
                _group(context, [
                  AppListRow(
                    icon: Icons.delete_outline_rounded,
                    title: localizations.translate('delete_account'),
                    subtitle: localizations.translate(
                      'permanently_delete_account',
                    ),
                    iconColor: AppColors.error,
                    onTap: () => _confirmDeleteAccount(context, localizations),
                  ),
                ]),
                SizedBox(height: 24.h),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _group(BuildContext context, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            children[i],
            if (i != children.length - 1)
              Divider(height: 1, color: AppColors.borderOf(context)),
          ],
        ],
      ),
    );
  }

  void _confirmDeleteAccount(
    BuildContext context,
    AppLocalizations localizations,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          localizations.translate('delete_account'),
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600),
        ),
        content: Text(
          localizations
              .translate('delete_account_body')
              .replaceAll('{email}', AppLinks.supportEmail),
          style: TextStyle(fontSize: 14.sp, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              localizations.translate('cancel'),
              style: TextStyle(
                color: AppColors.mutedOf(context),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await launchUrl(
                Uri.parse(AppLinks.deleteAccountUrl),
                mode: LaunchMode.externalApplication,
              );
            },
            child: Text(
              localizations.translate('request_deletion'),
              style: const TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
