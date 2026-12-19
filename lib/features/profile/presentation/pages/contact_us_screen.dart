import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/dashboard_widgets.dart'
    show dashboardCardDecoration;
import '../../../../shared/widgets/modern_alert.dart';

class ContactUsScreen extends StatelessWidget {
  const ContactUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(title: loc.translate('contact_us')),
          Expanded(
            child: ListView(
              padding: EdgeInsets.all(16.w),
              children: [
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(16.w),
                  decoration: dashboardCardDecoration(context),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 28.r,
                        backgroundColor:
                            Theme.of(context).brightness == Brightness.dark
                            ? AppColors.borderDark
                            : AppColors.lightSage,
                        child: Icon(
                          Icons.contact_support_rounded,
                          size: 28.sp,
                          color: AppColors.primary,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        loc.translate('get_in_touch'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.inkOf(context),
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        loc.translate('contact_us_subtitle'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: AppColors.mutedOf(context),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),
                AppSectionHeader(title: loc.translate('email_address')),
                SizedBox(height: 8.h),
                AppGroupedCard(
                  children: [
                    _contactRow(
                      context: context,
                      icon: Icons.support_agent_rounded,
                      title: loc.translate('support_email'),
                      value: 'azijulhoque076@gmail.com',
                      onCopy: () => _copyToClipboard(
                        context,
                        'azijulhoque076@gmail.com',
                        loc.translate('copied_to_clipboard'),
                      ),
                      onTap: () =>
                          _launchEmail(context, 'azijulhoque076@gmail.com'),
                    ),
                    _contactRow(
                      context: context,
                      icon: Icons.help_outline_rounded,
                      title: loc.translate('general_inquiries'),
                      value: 'shakibshovon.10@gmail.com',
                      onCopy: () => _copyToClipboard(
                        context,
                        'shakibshovon.10@gmail.com',
                        loc.translate('copied_to_clipboard'),
                      ),
                      onTap: () =>
                          _launchEmail(context, 'shakibshovon.10@gmail.com'),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                AppSectionHeader(title: loc.translate('phone_number')),
                SizedBox(height: 8.h),
                AppGroupedCard(
                  children: [
                    _contactRow(
                      context: context,
                      icon: Icons.phone_in_talk_rounded,
                      title: loc.translate('contact_number'),
                      value: '01856820397',
                      onCopy: () => _copyToClipboard(
                        context,
                        '01856820397',
                        loc.translate('copied_to_clipboard'),
                      ),
                      onTap: () => _launchPhone(context, '01856820397'),
                    ),
                    _contactRow(
                      context: context,
                      icon: Icons.support_rounded,
                      title: loc.translate('whatsapp_number'),
                      value: '01308831689',
                      onCopy: () => _copyToClipboard(
                        context,
                        '01308831689',
                        loc.translate('copied_to_clipboard'),
                      ),
                      onTap: () => _launchPhone(context, '01308831689'),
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

  Widget _contactRow({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String value,
    required VoidCallback onCopy,
    required VoidCallback onTap,
  }) {
    return AppListRow(
      icon: icon,
      title: title,
      subtitle: value,
      onTap: onTap,
      trailing: IconButton(
        onPressed: onCopy,
        icon: Icon(
          Icons.copy_rounded,
          color: AppColors.mutedOf(context),
          size: 20.sp,
        ),
        tooltip: AppLocalizations.of(context)!.translate('copy_email'),
      ),
    );
  }

  void _copyToClipboard(BuildContext context, String text, String message) {
    Clipboard.setData(ClipboardData(text: text));
    ModernAlert.show(
      context: context,
      type: AlertType.success,
      title: message,
      message: text,
      confirmText: AppLocalizations.of(context)!.translate('ok'),
    );
  }

  Future<void> _launchEmail(BuildContext context, String email) async {
    await _launchUri(context, Uri(scheme: 'mailto', path: email));
  }

  Future<void> _launchPhone(BuildContext context, String phone) async {
    await _launchUri(context, Uri(scheme: 'tel', path: phone));
  }

  Future<void> _launchUri(BuildContext context, Uri uri) async {
    try {
      final launched = await launchUrl(uri);
      if (!launched && context.mounted) {
        _showLaunchError(context);
      }
    } catch (_) {
      if (context.mounted) _showLaunchError(context);
    }
  }

  void _showLaunchError(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context)!.translate('unable_to_open_link'),
        ),
      ),
    );
  }
}
