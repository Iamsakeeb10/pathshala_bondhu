import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/providers/language_provider.dart';
import '../../../../app/theme/providers/header_theme_provider.dart';
import '../../../../app/theme/providers/theme_provider.dart';
import '../../../../core/constants/app_links.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/animated_dialog.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/custom_appbar.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final headerTheme = context.watch<HeaderThemeProvider?>();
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
                AppGroupedCard(
                  children: [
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
                  ],
                ),
                SizedBox(height: 16.h),
                AppSectionHeader(
                  title: localizations.translate('header_appearance'),
                ),
                SizedBox(height: 8.h),
                AppGroupedCard(
                  children: [
                    for (final preference in DashboardHeaderPreference.values)
                      AppListRow(
                        icon: _headerPreferenceIcon(preference),
                        title: _headerPreferenceLabel(
                          localizations,
                          preference,
                        ),
                        trailing: headerTheme?.preference == preference
                            ? Icon(
                                Icons.check_circle,
                                color: AppColors.primary,
                                size: 22.sp,
                              )
                            : const SizedBox.shrink(),
                        onTap: () => headerTheme?.setPreference(preference),
                      ),
                  ],
                ),
                SizedBox(height: 16.h),
                AppSectionHeader(title: localizations.translate('language')),
                SizedBox(height: 8.h),
                AppGroupedCard(
                  children: [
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
                  ],
                ),
                SizedBox(height: 16.h),
                AppSectionHeader(
                  title: localizations.translate('notifications'),
                ),
                SizedBox(height: 8.h),
                AppGroupedCard(
                  children: [
                    AppListRow(
                      icon: Icons.notifications_outlined,
                      title: localizations.translate('notifications'),
                      subtitle: localizations.translate(
                        'manage_notification_settings',
                      ),
                      onTap: () => context.push('/notification-settings'),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                AppSectionHeader(title: localizations.translate('about')),
                SizedBox(height: 8.h),
                AppGroupedCard(
                  children: [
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
                  ],
                ),
                SizedBox(height: 16.h),
                AppGroupedCard(
                  children: [
                    AppListRow(
                      icon: Icons.delete_outline_rounded,
                      title: localizations.translate('delete_account'),
                      subtitle: localizations.translate(
                        'permanently_delete_account',
                      ),
                      iconColor: AppColors.error,
                      onTap: () =>
                          _confirmDeleteAccount(context, localizations),
                    ),
                  ],
                ),
                SizedBox(height: 24.h),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _headerPreferenceLabel(
    AppLocalizations localizations,
    DashboardHeaderPreference preference,
  ) {
    switch (preference) {
      case DashboardHeaderPreference.auto:
        return localizations.translate('header_mode_auto');
      case DashboardHeaderPreference.morning:
        return localizations.translate('header_mode_morning');
      case DashboardHeaderPreference.afternoon:
        return localizations.translate('header_mode_afternoon');
      case DashboardHeaderPreference.evening:
        return localizations.translate('header_mode_evening');
    }
  }

  IconData _headerPreferenceIcon(DashboardHeaderPreference preference) {
    switch (preference) {
      case DashboardHeaderPreference.auto:
        return Icons.brightness_auto_rounded;
      case DashboardHeaderPreference.morning:
        return Icons.wb_twilight_rounded;
      case DashboardHeaderPreference.afternoon:
        return Icons.wb_sunny_outlined;
      case DashboardHeaderPreference.evening:
        return Icons.nights_stay_outlined;
    }
  }

  Future<void> _confirmDeleteAccount(
    BuildContext context,
    AppLocalizations localizations,
  ) async {
    final confirmed = await AnimatedDialog.show<bool>(
      context: context,
      title: localizations.translate('delete_account'),
      message: localizations
          .translate('delete_account_body')
          .replaceAll('{email}', AppLinks.supportEmail),
      icon: Icons.delete_outline_rounded,
      iconColor: AppColors.error,
      confirmText: localizations.translate('request_deletion'),
      cancelText: localizations.translate('cancel'),
      isDestructive: true,
      confirmColor: AppColors.error,
      onConfirm: () => Navigator.of(context).pop(true),
      onCancel: () => Navigator.of(context).pop(false),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      final launched = await launchUrl(
        Uri.parse(AppLinks.deleteAccountUrl),
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(localizations.translate('unable_to_open_link')),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(localizations.translate('unable_to_open_link')),
          ),
        );
      }
    }
  }
}
