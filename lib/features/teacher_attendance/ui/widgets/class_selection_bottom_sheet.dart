import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../data/models/teacher_attendance_models.dart';
import '../../provider/teacher_attendance_provider.dart';

class ClassSelectionBottomSheet extends StatefulWidget {
  final Function(TeacherClass, TeacherAcademicSession) onConfirmed;

  const ClassSelectionBottomSheet({super.key, required this.onConfirmed});

  static Future<void> show(
    BuildContext context, {
    required Function(TeacherClass, TeacherAcademicSession) onConfirmed,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => ClassSelectionBottomSheet(onConfirmed: onConfirmed),
    );
  }

  @override
  State<ClassSelectionBottomSheet> createState() =>
      _ClassSelectionBottomSheetState();
}

class _ClassSelectionBottomSheetState extends State<ClassSelectionBottomSheet> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TeacherAttendanceProvider>().fetchInitialData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16.r),
          topRight: Radius.circular(16.r),
        ),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20.h,
      ),
      child: Consumer<TeacherAttendanceProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return SizedBox(
              height: 200.h,
              child: const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            );
          }

          if (provider.errorMessage != null) {
            return Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline, color: AppColors.error, size: 40.sp),
                  SizedBox(height: 10.h),
                  Text(
                    l10n.translate('error_loading_data'),
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.inkOf(context),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    provider.errorMessage!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppColors.mutedOf(context),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  GradientButton(
                    text: l10n.translate('retry'),
                    onPressed: provider.fetchInitialData,
                    width: 140.w,
                    height: 48.h,
                  ),
                ],
              ),
            );
          }

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: EdgeInsets.symmetric(vertical: 12.h),
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppColors.grey300,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.translate('select_class_session'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.inkOf(context),
                      ),
                    ),
                    SizedBox(height: 20.h),
                    Text(
                      l10n.translate('academic_session'),
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.mutedOf(context),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceOf(context),
                        border: Border.all(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? AppColors.borderDark
                              : AppColors.border,
                        ),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<TeacherAcademicSession>(
                          value: provider.selectedSession,
                          isExpanded: true,
                          hint: Text(l10n.translate('choose_session')),
                          items: provider.sessions.map((session) {
                            return DropdownMenuItem(
                              value: session,
                              child: Text(
                                session.title +
                                    (session.isCurrent == '1'
                                        ? ' (${l10n.translate('current_session')})'
                                        : ''),
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) provider.selectSession(val);
                          },
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      l10n.translate('class_label'),
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.mutedOf(context),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? AppColors.borderDark
                              : AppColors.border,
                        ),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<TeacherClass>(
                          value: provider.selectedClass,
                          isExpanded: true,
                          hint: Text(l10n.translate('choose_class')),
                          items: provider.classes.map((cls) {
                            return DropdownMenuItem(
                              value: cls,
                              child: Text(cls.name),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) provider.selectClass(val);
                          },
                        ),
                      ),
                    ),
                    SizedBox(height: 24.h),
                    GradientButton(
                      text: l10n.translate('continue_label'),
                      onPressed:
                          (provider.selectedClass != null &&
                              provider.selectedSession != null)
                          ? () {
                              widget.onConfirmed(
                                provider.selectedClass!,
                                provider.selectedSession!,
                              );
                              Navigator.pop(context);
                            }
                          : null,
                    ),
                    SizedBox(height: 12.h),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
