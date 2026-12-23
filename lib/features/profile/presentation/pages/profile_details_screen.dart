import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../app/theme/providers/auth_provider.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/localization/ui_message_localizer.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/utils/image_url_helper.dart';
import '../../../../shared/utils/phone_dialer.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/dashboard_widgets.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../../auth/data/models/parent_models.dart';
import '../../../auth/data/models/teacher_models.dart';
import '../../providers/profile_provider.dart';

class ProfileDetailsScreen extends StatefulWidget {
  const ProfileDetailsScreen({super.key});

  @override
  State<ProfileDetailsScreen> createState() => _ProfileDetailsScreenState();
}

class _ProfileDetailsScreenState extends State<ProfileDetailsScreen> {
  bool _waitingForInitialLoad = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final auth = context.read<AuthProvider>();
      final profile = context.read<ProfileProvider>();

      try {
        if (auth.isParent) {
          await profile.fetchProfile(ProfileType.parent);
        } else if (auth.isTeacher) {
          await profile.fetchProfile(ProfileType.teacher);
        }
      } finally {
        if (mounted) setState(() => _waitingForInitialLoad = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,

      body: Column(
        children: [
          Builder(
            builder: (context) {
              final localizations = AppLocalizations.of(context)!;
              return CustomAppBar(
                title: localizations.translate('personal_information'),
                showBackButton: true, // show back button
                actions: [
                  AppBarCircleButton(
                    icon: Icons.edit_outlined,
                    onTap: () => context.push('/profile/details/edit'),
                    tooltip: localizations.translate('edit'),
                  ),
                ],
              );
            },
          ),
          Expanded(
            child: Consumer<ProfileProvider>(
              builder: (context, provider, child) {
                if (provider.teacherProfile == null &&
                    provider.parentProfile == null &&
                    (_waitingForInitialLoad || provider.isLoading)) {
                  return LoadingShimmer.alignedList(
                    itemCount: 5,
                    itemHeight: 72,
                  );
                }

                if (provider.errorMessage != null) {
                  Future<void> retry() async {
                    final auth = context.read<AuthProvider>();
                    if (auth.isParent) {
                      await provider.fetchProfile(ProfileType.parent);
                    } else if (auth.isTeacher) {
                      await provider.fetchProfile(ProfileType.teacher);
                    }
                  }

                  return AppRefreshable(
                    onRefresh: retry,
                    child: ErrorState(
                      message: provider.errorMessage!,
                      onRetry: retry,
                    ),
                  );
                }

                final auth = context.read<AuthProvider>();

                if (auth.isParent && provider.parentProfile != null) {
                  return _buildParentProfile(provider.parentProfile!);
                } else if (auth.isTeacher && provider.teacherProfile != null) {
                  return _buildTeacherProfile(provider.teacherProfile!);
                }

                return AppRefreshable(
                  onRefresh: () async {
                    final auth = context.read<AuthProvider>();
                    if (auth.isParent) {
                      await provider.fetchProfile(ProfileType.parent);
                    } else if (auth.isTeacher) {
                      await provider.fetchProfile(ProfileType.teacher);
                    }
                  },
                  child: EmptyState(
                    icon: Icons.person_off_outlined,
                    message: AppLocalizations.of(
                      context,
                    )!.translate('no_profile_data_found'),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParentProfile(ParentUser user) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Builder(
            builder: (context) {
              final localizations = AppLocalizations.of(context)!;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildAvatarSection(user.fatherName, null),
                  SizedBox(height: 32.h),
                  _buildSectionTitle(
                    localizations.translate('personal_information'),
                  ),
                  SizedBox(height: 12.h),
                  _buildInfoCard([
                    _InfoItem(
                      icon: Icons.person_outline,
                      label: localizations.translate('father_name'),
                      value: localizeFallbackName(context, user.fatherName),
                    ),
                    _InfoItem(
                      icon: Icons.person_outline,
                      label: localizations.translate('mother_name'),
                      value:
                          user.motherName ??
                          localizations.translate('not_available'),
                    ),
                    _InfoItem(
                      icon: Icons.work_outline,
                      label: localizations.translate('father_job'),
                      value:
                          user.fatherJob ??
                          localizations.translate('not_available'),
                    ),
                    _InfoItem(
                      icon: Icons.work_outline,
                      label: localizations.translate('mother_job'),
                      value:
                          user.motherJob ??
                          localizations.translate('not_available'),
                    ),
                  ]),
                  SizedBox(height: 24.h),
                  _buildSectionTitle(
                    localizations.translate('contact_details'),
                  ),
                  SizedBox(height: 12.h),
                  _buildInfoCard([
                    _InfoItem(
                      icon: Icons.phone_outlined,
                      label: localizations.translate('phone'),
                      value: user.parentPhone,
                      onTap: user.parentPhone.trim().isEmpty
                          ? null
                          : () => openPhoneDialer(context, user.parentPhone),
                    ),
                    _InfoItem(
                      icon: Icons.location_on_outlined,
                      label: localizations.translate('address'),
                      value:
                          user.address ??
                          localizations.translate('not_available'),
                    ),
                  ]),
                  SizedBox(height: 32.h),
                ],
              );
            },
          ),
          SizedBox(height: 24.h),
        ],
      ),
    );
  }

  Widget _buildTeacherProfile(TeacherUserWithDetails user) {
    final teacher = user.teacher;
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Builder(
            builder: (context) {
              final localizations = AppLocalizations.of(context)!;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildAvatarSection(user.name, user.avatar),
                  SizedBox(height: 32.h),
                  _buildSectionTitle(
                    localizations.translate('personal_information'),
                  ),
                  SizedBox(height: 12.h),
                  _buildInfoCard([
                    _InfoItem(
                      icon: Icons.person_outline,
                      label: localizations.translate('name'),
                      value: localizeFallbackName(context, user.name),
                    ),
                    _InfoItem(
                      icon: Icons.email_outlined,
                      label: localizations.translate('email'),
                      value: user.email,
                    ),
                    if (teacher != null) ...[
                      _InfoItem(
                        icon: Icons.school_outlined,
                        label: localizations.translate('department'),
                        value: teacher.department,
                      ),
                      _InfoItem(
                        icon: Icons.stars_outlined,
                        label: localizations.translate('specialization'),
                        value: teacher.specialization,
                      ),
                      _InfoItem(
                        icon: Icons.description_outlined,
                        label: localizations.translate('bio'),
                        value:
                            teacher.bio ??
                            localizations.translate('not_available'),
                      ),
                    ],
                  ]),
                  SizedBox(height: 32.h),
                  _buildChangePasswordButton(context),
                ],
              );
            },
          ),
          SizedBox(height: 24.h),
        ],
      ),
    );
  }

  Widget _buildAvatarSection(String name, String? avatar) {
    return Center(
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.borderDark
                      : AppColors.lightSage,
                ),
                child: Container(
                  padding: EdgeInsets.all(3.w),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(context).cardColor,
                  ),
                  child: CircleAvatar(
                    radius: 60.r,
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: ImageUrlHelper.resolveAvatarUrl(avatar).isNotEmpty
                        ? ClipOval(
                            child: CachedNetworkImage(
                              imageUrl: ImageUrlHelper.resolveAvatarUrl(avatar),
                              fit: BoxFit.cover,
                              width: 120.r,
                              height: 120.r,
                              placeholder: (context, url) => Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppColors.primary,
                                  ),
                                ),
                              ),
                              errorWidget: (context, url, error) => Text(
                                name.isNotEmpty ? name[0].toUpperCase() : '?',
                                style: TextStyle(
                                  fontSize: 44.sp,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          )
                        : Text(
                            name.isNotEmpty ? name[0].toUpperCase() : '?',
                            style: TextStyle(
                              fontSize: 44.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                  ),
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.surfaceOf(context),
                      width: 3,
                    ),
                  ),
                  child: Icon(
                    Icons.badge_outlined,
                    color: AppColors.onPrimary,
                    size: 18.sp,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Text(
              name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.inkOf(context),
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4.w,
          height: 20.h,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(2.r),
          ),
        ),
        SizedBox(width: 8.w),
        Text(
          title,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color:
                Theme.of(context).textTheme.titleLarge?.color ??
                AppColors.textPrimary,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard(List<_InfoItem> items) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: dashboardCardDecoration(context),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          final displayValue = item.value.trim().isEmpty
              ? AppLocalizations.of(context)!.translate('not_available')
              : item.value;
          return Column(
            children: [
              if (index > 0)
                Divider(height: 1, color: AppColors.borderOf(context)),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: EdgeInsets.all(10.w),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.borderDark
                            : AppColors.lightSage,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Icon(
                        item.icon,
                        color: AppColors.primary,
                        size: 20.sp,
                      ),
                    ),
                    SizedBox(width: 14.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.label,
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: AppColors.mutedOf(context),
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.2,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            displayValue,
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15.sp,
                              color: AppColors.inkOf(context),
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (item.onTap != null)
                      IconButton(
                        tooltip: AppLocalizations.of(
                          context,
                        )!.translate('call'),
                        onPressed: item.onTap,
                        icon: Icon(
                          Icons.call_outlined,
                          size: 20.sp,
                          color: AppColors.primary,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildChangePasswordButton(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return GradientButton(
      text: localizations.translate('change_password'),
      icon: Icons.lock_reset_rounded,
      onPressed: () => context.push('/profile/details/change-password'),
    );
  }
}

class _InfoItem {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  _InfoItem({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });
}
