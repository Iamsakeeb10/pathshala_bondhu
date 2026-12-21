import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../app/theme/providers/auth_provider.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../../../shared/widgets/modern_alert.dart';
import '../../../../shared/widgets/school_logo.dart';
import '../../../teachers/provider/teachers_provider.dart';
import '../../providers/profile_provider.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    final provider = context.read<ProfileProvider>();
    final auth = context.read<AuthProvider>();

    if (auth.isParent && provider.parentProfile != null) {
      final p = provider.parentProfile!;
      _controllers['father_name'] = TextEditingController(text: p.fatherName);
      _controllers['mother_name'] = TextEditingController(text: p.motherName);
      _controllers['father_job'] = TextEditingController(text: p.fatherJob);
      _controllers['mother_job'] = TextEditingController(text: p.motherJob);
      _controllers['parent_phone'] = TextEditingController(text: p.parentPhone);
      _controllers['address'] = TextEditingController(text: p.address);
    } else if (auth.isTeacher && provider.teacherProfile != null) {
      final t = provider.teacherProfile!;
      final details = t.teacher;
      _controllers['name'] = TextEditingController(text: t.name);
      _controllers['email'] = TextEditingController(text: t.email);
      if (details != null) {
        _controllers['department'] = TextEditingController(
          text: details.department,
        );
        _controllers['specialization'] = TextEditingController(
          text: details.specialization,
        );
        _controllers['bio'] = TextEditingController(text: details.bio);
      }
    }
  }

  @override
  void dispose() {
    _controllers.forEach((_, controller) => controller.dispose());
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<ProfileProvider>();
    final auth = context.read<AuthProvider>();
    final l10n = AppLocalizations.of(context)!;

    final Map<String, dynamic> data = {};
    _controllers.forEach((key, controller) {
      data[key] = controller.text;
    });

    bool success = false;
    if (auth.isParent) {
      success = await provider.updateParentProfile(data);
    } else if (auth.isTeacher) {
      success = await provider.updateTeacherProfile(data);
    }

    if (success && mounted) {
      if (auth.isParent && provider.parentProfile != null) {
        await auth.updateCurrentUser(name: provider.parentProfile!.fatherName);
      } else if (auth.isTeacher && provider.teacherProfile != null) {
        await auth.updateCurrentUser(
          name: provider.teacherProfile!.name,
          email: provider.teacherProfile!.email,
          avatarUrl: provider.teacherProfile!.avatar,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.translate('profile_updated')),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
        ),
      );
      context.pop();
    } else if (mounted && provider.errorMessage != null) {
      ModernAlert.show(
        context: context,
        type: AlertType.error,
        title: l10n.translate('error'),
        message: provider.errorMessage!,
        confirmText: l10n.translate('ok'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final l10n = AppLocalizations.of(context)!;
    final profile = context.watch<ProfileProvider>();
    final teachers = context.watch<TeachersProvider>();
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
            title: l10n.translate('edit_profile'),
            showBackButton: true,
            titleLeading: logoUrl != null && logoUrl.isNotEmpty
                ? SchoolLogo(logoUrl: logoUrl, size: 30)
                : null,
          ),
          Expanded(
            child: Consumer<ProfileProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircularProgressIndicator(
                          color: AppColors.primary,
                          strokeWidth: 3,
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          l10n.translate('saving_changes'),
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: AppColors.mutedOf(context),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    16.w,
                    16.h,
                    16.w,
                    16.h + MediaQuery.of(context).viewInsets.bottom,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInfoBox(l10n),
                        SizedBox(height: 24.h),
                        if (auth.isParent) ..._buildParentFields(l10n),
                        if (auth.isTeacher) ..._buildTeacherFields(l10n),
                        SizedBox(height: 16.h),
                        GradientButton(
                          text: l10n.translate('save_changes'),
                          icon: Icons.check_circle_outline_rounded,
                          onPressed: _saveProfile,
                        ),
                        SizedBox(height: 24.h),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoBox(AppLocalizations l10n) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.surfaceDark
            : AppColors.lightSage,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: AppColors.primary,
            size: 24.sp,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              l10n.translate('edit_profile_hint'),
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.mutedOf(context),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildParentFields(AppLocalizations l10n) {
    return [
      _buildTextField(
        l10n,
        'father_name',
        l10n.translate('father_name'),
        Icons.person_outline,
        required: true,
      ),
      _buildTextField(
        l10n,
        'mother_name',
        l10n.translate('mother_name'),
        Icons.person_outline,
      ),
      _buildTextField(
        l10n,
        'father_job',
        l10n.translate('father_job'),
        Icons.work_outline,
      ),
      _buildTextField(
        l10n,
        'mother_job',
        l10n.translate('mother_job'),
        Icons.work_outline,
      ),
      _buildTextField(
        l10n,
        'parent_phone',
        l10n.translate('phone_number'),
        Icons.phone_outlined,
        required: true,
        keyboardType: TextInputType.phone,
      ),
      _buildTextField(
        l10n,
        'address',
        l10n.translate('address'),
        Icons.location_on_outlined,
        maxLines: 3,
      ),
    ];
  }

  List<Widget> _buildTeacherFields(AppLocalizations l10n) {
    return [
      _buildTextField(
        l10n,
        'name',
        l10n.translate('name'),
        Icons.person_outline,
        required: true,
      ),
      _buildTextField(
        l10n,
        'email',
        l10n.translate('email'),
        Icons.email_outlined,
        required: true,
        keyboardType: TextInputType.emailAddress,
      ),
      _buildTextField(
        l10n,
        'department',
        l10n.translate('department'),
        Icons.school_outlined,
        required: true,
      ),
      _buildTextField(
        l10n,
        'specialization',
        l10n.translate('specialization'),
        Icons.stars_outlined,
        required: true,
      ),
      _buildTextField(
        l10n,
        'bio',
        l10n.translate('bio'),
        Icons.description_outlined,
        maxLines: 4,
      ),
    ];
  }

  Widget _buildTextField(
    AppLocalizations l10n,
    String key,
    String label,
    IconData icon, {
    bool required = false,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: CustomTextField(
        controller: _controllers[key],
        label: label + (required ? ' *' : ''),
        hint: '${l10n.translate('enter_value')} $label',
        prefixIcon: Icon(icon, size: 22.sp, color: AppColors.primary),
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: required
            ? (v) =>
                  v?.isEmpty == true ? l10n.translate('field_required') : null
            : null,
      ),
    );
  }
}
