import '../../../../shared/widgets/loading_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../data/services/admin_parents_service.dart';
import '../../models/admin_parent.dart';
import '../../models/admin_session.dart';
import '../../providers/admin_parent_detail_provider.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_module_access.dart';
import '../widgets/admin_form_widgets.dart';
import 'admin_parent_form_screen.dart';
import 'admin_student_detail_screen.dart';

class AdminParentDetailScreen extends StatefulWidget {
  final String parentId;
  final AdminSession session;
  final AdminParentsService? service;

  const AdminParentDetailScreen({
    super.key,
    required this.parentId,
    required this.session,
    this.service,
  });

  @override
  State<AdminParentDetailScreen> createState() =>
      _AdminParentDetailScreenState();
}

class _AdminParentDetailScreenState extends State<AdminParentDetailScreen> {
  late final AdminParentsService _service;
  late final AdminParentDetailProvider _provider;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AdminParentsService();
    _provider = AdminParentDetailProvider(service: _service);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void didUpdateWidget(covariant AdminParentDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.parentId != widget.parentId) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _load(force: true));
    }
  }

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  Future<void> _load({bool force = false}) async {
    if (!mounted) return;
    await _provider.load(widget.parentId, force: force);
  }

  Future<void> _edit(AdminParent parent) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AdminParentFormScreen(
          parentId: parent.id,
          session: widget.session,
          service: _service,
        ),
      ),
    );
    if (changed == true && mounted) {
      await _provider.refresh();
      if (mounted) {
        showAdminSnack(
          context,
          AppLocalizations.of(context)!.translate('admin_parent_saved'),
        );
      }
    }
  }

  Future<void> _openChild(String studentId) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AdminStudentDetailScreen(
          studentId: studentId,
          session: widget.session,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AdminParentDetailProvider>.value(
      value: _provider,
      child: Consumer<AdminParentDetailProvider>(
        builder: (context, provider, _) {
          final l10n = AppLocalizations.of(context)!;
          final policy = AdminAccessPolicy(widget.session);
          final parent = provider.parent;
          final canEdit =
              canManageParents(policy, AdminAction.edit) &&
              !provider.isForbidden;

          Widget body;
          if ((parent != null && parent.id != widget.parentId.trim()) ||
              ((provider.isLoading || !provider.isInitialized) &&
                  parent == null)) {
            body = Center(child: LoadingShimmer.list());
          } else if ((provider.hasError || provider.isForbidden) &&
              parent == null) {
            body = ErrorState(
              message: localizeAdminError(
                context,
                provider.errorMessage ??
                    l10n.translate('admin_unexpected_error'),
              ),
              onRetry: () => _load(force: true),
            );
          } else if (parent == null) {
            body = EmptyState(
              message: l10n.translate('admin_no_parents'),
              icon: Icons.family_restroom_outlined,
            );
          } else {
            body = AppRefreshable(
              onRefresh: () => _load(force: true),
              child: _content(
                context,
                l10n,
                parent,
                canEdit: canEdit,
                canViewStudents: policy.canViewStudents,
              ),
            );
          }

          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: Column(
              children: [
                CustomAppBar(
                  title: l10n.translate('admin_parent_profile'),
                  subtitle: parent?.displayName.trim().isNotEmpty == true
                      ? parent!.displayName.trim()
                      : null,
                  actions: [
                    if (parent != null && canEdit)
                      IconAction(
                        icon: Icons.edit_outlined,
                        tooltip: l10n.translate('admin_edit_parent'),
                        onTap: () => _edit(parent),
                      ),
                  ],
                ),
                Expanded(child: body),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _content(
    BuildContext context,
    AppLocalizations l10n,
    AdminParent parent, {
    required bool canEdit,
    required bool canViewStudents,
  }) {
    final name = parent.displayName.trim().isEmpty
        ? l10n.translate('not_available')
        : parent.displayName.trim();
    final phone = parent.phone?.trim() ?? '';
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 28.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.surfaceOf(context),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: AppColors.borderOf(context)),
            ),
            child: Row(
              children: [
                Container(
                  width: 64.w,
                  height: 64.w,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.lightSage,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    initial,
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: TextStyle(
                          fontSize: 19.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.inkOf(context),
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        '${l10n.translate('parent_id')}: ${_valueOrNA(l10n, parent.displayId)}',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: AppColors.mutedOf(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              if (canEdit) ...[
                Expanded(
                  child: CustomButton(
                    text: l10n.translate('admin_edit_parent'),
                    icon: Icons.edit_outlined,
                    isOutlined: true,
                    onPressed: () => _edit(parent),
                  ),
                ),
                if (phone.isNotEmpty) SizedBox(width: 10.w),
              ],
              if (phone.isNotEmpty)
                Expanded(
                  child: CustomButton(
                    text: l10n.translate('admin_call_parent'),
                    icon: Icons.call_outlined,
                    onPressed: () => openAdminPhone(
                      context,
                      phone,
                      l10n.translate('admin_call_unavailable'),
                      l10n.translate('admin_call_failed'),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 18.h),
          AppSectionHeader(title: l10n.translate('admin_parent_profile')),
          AppGroupedCard(
            children: [
              _row(
                context,
                l10n,
                icon: Icons.badge_outlined,
                label: l10n.translate('parent_id'),
                value: _valueOrNA(l10n, parent.displayId),
              ),
              _row(
                context,
                l10n,
                icon: Icons.male_rounded,
                label: l10n.translate('father_name'),
                value: _valueOrNA(l10n, parent.fatherName),
              ),
              _row(
                context,
                l10n,
                icon: Icons.female_rounded,
                label: l10n.translate('mother_name'),
                value: _valueOrNA(l10n, parent.motherName),
              ),
              _row(
                context,
                l10n,
                icon: Icons.phone_outlined,
                label: l10n.translate('phone'),
                value: _valueOrNA(l10n, phone),
                onTap: phone.isEmpty
                    ? null
                    : () => openAdminPhone(
                        context,
                        phone,
                        l10n.translate('admin_call_unavailable'),
                        l10n.translate('admin_call_failed'),
                      ),
              ),
              _row(
                context,
                l10n,
                icon: Icons.mail_outline_rounded,
                label: l10n.translate('email'),
                value: _valueOrNA(l10n, parent.email),
              ),
              _row(
                context,
                l10n,
                icon: Icons.work_outline_rounded,
                label: l10n.translate('father_job'),
                value: _valueOrNA(l10n, parent.fatherJob),
              ),
              _row(
                context,
                l10n,
                icon: Icons.work_outline_rounded,
                label: l10n.translate('mother_job'),
                value: _valueOrNA(l10n, parent.motherJob),
              ),
              _row(
                context,
                l10n,
                icon: Icons.home_outlined,
                label: l10n.translate('address'),
                value: _valueOrNA(l10n, parent.address),
              ),
            ],
          ),
          SizedBox(height: 18.h),
          AppSectionHeader(title: l10n.translate('admin_parent_children')),
          if (parent.children.isEmpty)
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: AppColors.surfaceOf(context),
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: AppColors.borderOf(context)),
              ),
              child: Text(
                l10n.translate('admin_no_children'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.sp,
                  color: AppColors.mutedOf(context),
                ),
              ),
            )
          else
            AppGroupedCard(
              children: [
                for (final child in parent.children)
                  AppListRow(
                    icon: Icons.school_outlined,
                    title: child.name.trim().isEmpty
                        ? _valueOrNA(l10n, child.id)
                        : child.name.trim(),
                    subtitle: _childSubtitle(l10n, child),
                    onTap: canViewStudents && child.id.trim().isNotEmpty
                        ? () => _openChild(child.id.trim())
                        : null,
                    trailing: canViewStudents && child.id.trim().isNotEmpty
                        ? null
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context,
    AppLocalizations l10n, {
    required IconData icon,
    required String label,
    required String value,
    VoidCallback? onTap,
  }) {
    return AppListRow(
      icon: icon,
      title: label,
      subtitle: value,
      onTap: onTap,
      trailing: onTap == null
          ? const SizedBox.shrink()
          : Icon(
              Icons.chevron_right_rounded,
              color: AppColors.mutedOf(context),
            ),
    );
  }

  static String _valueOrNA(AppLocalizations l10n, String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? l10n.translate('not_available') : trimmed;
  }

  static String? _childSubtitle(AppLocalizations l10n, AdminParentChild child) {
    final parts = [
      if ((child.className ?? '').trim().isNotEmpty) child.className!.trim(),
      if ((child.rollNo ?? '').trim().isNotEmpty)
        '${l10n.translate('roll')} ${child.rollNo!.trim()}',
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }
}
