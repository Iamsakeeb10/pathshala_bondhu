import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_surface_dropdown.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../data/models/teacher_attendance_models.dart';
import '../../provider/teacher_attendance_provider.dart';
import '../../../admin/presentation/widgets/admin_list_ui.dart';

class ClassSelectionBottomSheet extends StatefulWidget {
  final Function(TeacherClass, TeacherAcademicSession) onConfirmed;

  const ClassSelectionBottomSheet({super.key, required this.onConfirmed});

  static Future<void> show(
    BuildContext context, {
    required Function(TeacherClass, TeacherAcademicSession) onConfirmed,
  }) {
    return guardAdminBottomSheet(
      () => showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (context) =>
            ClassSelectionBottomSheet(onConfirmed: onConfirmed),
      ),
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
      final provider = context.read<TeacherAttendanceProvider>();
      if (provider.classes.isEmpty || provider.sessions.isEmpty) {
        provider.fetchInitialData();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.r),
          topRight: Radius.circular(24.r),
        ),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20.h,
      ),
      child: Consumer<TeacherAttendanceProvider>(
        builder: (context, provider, child) {
          if (provider.isLoadingClasses && provider.classes.isEmpty) {
            return LoadingShimmer.alignedList(itemCount: 3, itemHeight: 48);
          }

          if (provider.errorMessage != null && provider.classes.isEmpty) {
            return Padding(
              padding: EdgeInsets.all(20.w),
              child: ErrorState(
                message: provider.errorMessage!,
                onRetry: () => provider.fetchInitialData(force: true),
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
                  color: AppColors.borderOf(context),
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
                    AppSurfaceDropdown<TeacherAcademicSession>(
                      value: provider.selectedSession,
                      hint: l10n.translate('choose_session'),
                      items: provider.sessions.map((session) {
                        return DropdownMenuItem(
                          value: session,
                          child: Text(
                            session.title +
                                (session.isCurrent == '1'
                                    ? ' (${l10n.translate('current_session')})'
                                    : ''),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) provider.selectSession(val);
                      },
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
                    AppSurfaceDropdown<TeacherClass>(
                      value: provider.selectedClass,
                      hint: l10n.translate('choose_class'),
                      items: provider.classes.map((cls) {
                        return DropdownMenuItem(
                          value: cls,
                          child: Text(
                            cls.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) provider.selectClass(val);
                      },
                    ),
                    SizedBox(height: 24.h),
                    CustomButton(
                      text: l10n.translate('continue_label'),
                      onPressed: () {
                        if (provider.selectedClass == null ||
                            provider.selectedSession == null) {
                          return;
                        }
                        widget.onConfirmed(
                          provider.selectedClass!,
                          provider.selectedSession!,
                        );
                        Navigator.pop(context);
                      },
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
