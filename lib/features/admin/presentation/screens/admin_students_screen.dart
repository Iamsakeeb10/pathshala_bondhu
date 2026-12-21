import '../../../../shared/widgets/loading_shimmer.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_filter_chip.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/app_search_field.dart';
import '../../../../shared/widgets/app_surface_dropdown.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../data/services/admin_parents_service.dart';
import '../../data/services/admin_students_service.dart';
import '../../models/admin_admission.dart';
import '../../models/admin_parent.dart';
import '../../models/admin_session.dart';
import '../../models/admin_student.dart';
import '../../providers/admin_admissions_provider.dart';
import '../../providers/admin_parents_provider.dart';
import '../../providers/admin_students_provider.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_module_access.dart';
import '../../utils/admin_navigation.dart';
import '../widgets/admin_drawer_scope.dart';
import '../widgets/admin_form_widgets.dart';
import '../widgets/admin_menu_button.dart';
import 'admin_admission_form_screen.dart';
import 'admin_admission_receipt_screen.dart';
import 'admin_parent_detail_screen.dart';
import 'admin_parent_form_screen.dart';
import 'admin_student_detail_screen.dart';

class AdminStudentsScreen extends StatefulWidget {
  final AdminSession session;
  final AdminStudentsService? studentsService;
  final AdminParentsService? parentsService;
  final AdminNavigationRequest? navigationRequest;

  const AdminStudentsScreen({
    super.key,
    required this.session,
    this.studentsService,
    this.parentsService,
    this.navigationRequest,
  });

  @override
  State<AdminStudentsScreen> createState() => _AdminStudentsScreenState();
}

class _AdminStudentsScreenState extends State<AdminStudentsScreen> {
  late final AdminStudentsService _studentsService;
  late final AdminParentsService _parentsService;
  late final AdminStudentsProvider _studentsProvider;
  late final AdminAdmissionsProvider _admissionsProvider;
  late final AdminParentsProvider _parentsProvider;

  final _studentSearchController = TextEditingController();
  final _parentSearchController = TextEditingController();
  Timer? _studentSearchDebounce;
  String _section = 'students';
  int? _handledNavigation;

  AdminAccessPolicy get _policy => AdminAccessPolicy(widget.session);

  @override
  void initState() {
    super.initState();
    _studentsService = widget.studentsService ?? AdminStudentsService();
    _parentsService = widget.parentsService ?? AdminParentsService();
    _studentsProvider = AdminStudentsProvider(service: _studentsService);
    _admissionsProvider = AdminAdmissionsProvider(service: _studentsService);
    _parentsProvider = AdminParentsProvider(service: _parentsService);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initialize();
      _applyNavigation();
    });
  }

  @override
  void didUpdateWidget(covariant AdminStudentsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.session.user.id != widget.session.user.id) {
      _initialize();
    }
    if (oldWidget.navigationRequest?.sequence !=
        widget.navigationRequest?.sequence) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _applyNavigation());
    }
  }

  void _applyNavigation() {
    final request = widget.navigationRequest;
    if (!mounted || request == null || request.sequence == _handledNavigation) {
      return;
    }
    _handledNavigation = request.sequence;
    final section = request.section;
    if (section != null && section != _section) {
      setState(() => _section = section);
    }
    if (request.openAdmissionForm &&
        canManageStudents(_policy, AdminAction.create)) {
      _openAdmissionCreate();
      return;
    }
    final admissionId = request.admissionId?.trim() ?? '';
    if (admissionId.isNotEmpty) {
      _openAdmissionReceipt(admissionId);
    }
  }

  Future<void> _openAdmissionReceipt(String admissionId) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AdminAdmissionReceiptScreen(
          admissionId: admissionId,
          session: widget.session,
          service: _studentsService,
        ),
      ),
    );
    if (changed == true && mounted) {
      await _admissionsProvider.refresh();
    }
  }

  @override
  void dispose() {
    _studentSearchDebounce?.cancel();
    _studentSearchController.dispose();
    _parentSearchController.dispose();
    _studentsProvider.dispose();
    _admissionsProvider.dispose();
    _parentsProvider.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    if (!mounted) return;
    final policy = _policy;
    if (policy.canViewStudents) {
      await Future.wait([
        _studentsProvider.initialize(),
        _admissionsProvider.initialize(),
      ]);
    }
    if (policy.canViewParents) {
      await _parentsProvider.initialize();
    }
  }

  void _onStudentSearchChanged(String value) {
    _studentSearchDebounce?.cancel();
    if (value.trim().isEmpty) {
      _studentsProvider.updateQuery('');
      return;
    }
    _studentSearchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) _studentsProvider.updateQuery(value);
    });
  }

  void _onParentSearchChanged(String value) {
    _parentsProvider.updateQuery(value);
  }

  Future<void> _openStudent(AdminStudent student) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AdminStudentDetailScreen(
          studentId: student.id,
          session: widget.session,
          service: _studentsService,
        ),
      ),
    );
    if (mounted) await _studentsProvider.refresh();
  }

  Future<void> _openAdmissionCreate() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AdminAdmissionFormScreen(
          session: widget.session,
          service: _studentsService,
        ),
      ),
    );
    if (changed == true && mounted) {
      await Future.wait([
        _admissionsProvider.refresh(),
        _studentsProvider.refresh(),
      ]);
    }
  }

  Future<void> _openParentCreate() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AdminParentFormScreen(
          session: widget.session,
          service: _parentsService,
        ),
      ),
    );
    if (changed == true && mounted) {
      await _parentsProvider.refresh();
      if (mounted) {
        showAdminSnack(
          context,
          AppLocalizations.of(context)!.translate('admin_parent_saved'),
        );
      }
    }
  }

  Future<void> _openParent(String parentId) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AdminParentDetailScreen(
          parentId: parentId,
          session: widget.session,
          service: _parentsService,
        ),
      ),
    );
    if (mounted) await _parentsProvider.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AdminStudentsProvider>.value(
          value: _studentsProvider,
        ),
        ChangeNotifierProvider<AdminAdmissionsProvider>.value(
          value: _admissionsProvider,
        ),
        ChangeNotifierProvider<AdminParentsProvider>.value(
          value: _parentsProvider,
        ),
      ],
      child: Builder(
        builder: (context) {
          final l10n = AppLocalizations.of(context)!;
          final policy = _policy;
          final canViewStudents = policy.canViewStudents;
          final canViewParents = policy.canViewParents;
          final sections = <String>[
            if (canViewStudents) 'students',
            if (canViewStudents) 'admissions',
            if (canViewParents) 'parents',
          ];
          final activeSection = sections.contains(_section)
              ? _section
              : (sections.isEmpty ? '' : sections.first);

          Widget body;
          if (sections.isEmpty) {
            body = ErrorState(
              message: l10n.translate('admin_permission_denied'),
              icon: Icons.lock_outline_rounded,
            );
          } else {
            Widget content;
            if (activeSection == 'students') {
              content = _studentsSection(context, l10n);
            } else if (activeSection == 'admissions') {
              content = _admissionsSection(context, l10n);
            } else {
              content = _parentsSection(context, l10n);
            }
            body = Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 2.h, 16.w, 6.h),
                  child: AppFilterChipRow(
                    children: [
                      if (canViewStudents)
                        AppFilterChip(
                          label: l10n.translate('students'),
                          selected: activeSection == 'students',
                          onTap: () => setState(() => _section = 'students'),
                        ),
                      if (canViewStudents)
                        AppFilterChip(
                          label: l10n.translate('admin_admissions'),
                          selected: activeSection == 'admissions',
                          onTap: () => setState(() => _section = 'admissions'),
                        ),
                      if (canViewParents)
                        AppFilterChip(
                          label: l10n.translate('parents'),
                          selected: activeSection == 'parents',
                          onTap: () => setState(() => _section = 'parents'),
                        ),
                    ],
                  ),
                ),
                Expanded(child: content),
              ],
            );
          }

          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: Column(
              children: [
                CustomAppBar(
                  title: l10n.translate('students'),
                  subtitle: l10n.translate('admin_students_subtitle'),
                  showBackButton: false,
                  leading: AdminDrawerScope.maybeOf(context) == null
                      ? null
                      : const AdminMenuButton(),
                ),
                Expanded(child: body),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _studentsSection(BuildContext context, AppLocalizations l10n) {
    final provider = context.watch<AdminStudentsProvider>();
    final canCreate = canManageStudents(_policy, AdminAction.create);
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 8.h),
          child: AppSearchField(
            controller: _studentSearchController,
            hintText: l10n.translate('admin_search_students'),
            onChanged: _onStudentSearchChanged,
            onClear: () => _onStudentSearchChanged(''),
            isBusy: provider.isLoading,
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: AppFilterChipRow(
            children: [
              AppFilterChip(
                label: l10n.translate('admin_current'),
                selected: provider.status == 'current',
                onTap: () => provider.updateStatus('current'),
              ),
              AppFilterChip(
                label: l10n.translate('admin_left'),
                selected: provider.status == 'left',
                onTap: () => provider.updateStatus('left'),
              ),
            ],
          ),
        ),
        SizedBox(height: 8.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: AppSurfaceDropdown<String>(
            value: provider.classId ?? '',
            hint: l10n.translate('admin_all_class_batches'),
            items: [
              DropdownMenuItem(
                value: '',
                child: Text(l10n.translate('admin_all_class_batches')),
              ),
              for (final option in provider.classOptions)
                DropdownMenuItem(
                  value: option.id,
                  child: Text(
                    option.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (value) => provider.updateClassFilter(
              (value ?? '').trim().isEmpty ? null : value,
            ),
          ),
        ),
        if (canCreate) ...[
          SizedBox(height: 10.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: CustomButton(
              key: const ValueKey('admin_admit_student_button'),
              text: l10n.translate('admin_admit_student'),
              icon: Icons.person_add_alt_1_outlined,
              height: 44.h,
              onPressed: _openAdmissionCreate,
            ),
          ),
        ],
        SizedBox(height: 8.h),
        Expanded(
          child: _studentsList(context, l10n, provider, canCreate: canCreate),
        ),
      ],
    );
  }

  Widget _studentsList(
    BuildContext context,
    AppLocalizations l10n,
    AdminStudentsProvider provider, {
    required bool canCreate,
  }) {
    if (provider.isLoading && provider.students.isEmpty) {
      return Center(child: LoadingShimmer.list());
    }
    if ((provider.hasError || provider.isForbidden) &&
        provider.students.isEmpty) {
      return ErrorState(
        message: localizeAdminError(
          context,
          provider.errorMessage ?? l10n.translate('admin_unexpected_error'),
        ),
        onRetry: provider.retry,
      );
    }
    if (provider.students.isEmpty) {
      return AppRefreshable(
        onRefresh: provider.refresh,
        child: EmptyState(
          message: l10n.translate('admin_no_students'),
          subMessage: l10n.translate('admin_no_students_hint'),
          icon: Icons.groups_outlined,
          actionLabel: canCreate ? l10n.translate('admin_admit_student') : null,
          onAction: canCreate ? _openAdmissionCreate : null,
        ),
      );
    }
    return AppRefreshable(
      onRefresh: provider.refresh,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
        child: Column(
          children: [
            if (provider.hasError) ...[
              _inlineError(
                context,
                l10n,
                provider.errorMessage,
                provider.retry,
              ),
              SizedBox(height: 8.h),
            ],
            AppGroupedCard(
              children: [
                for (final student in provider.students)
                  AppListRow(
                    key: ValueKey('admin_student_${student.id}'),
                    icon: Icons.person_outline_rounded,
                    title: student.name.trim().isEmpty
                        ? '#${student.displayId}'
                        : student.name.trim(),
                    subtitle: _studentSubtitle(l10n, student),
                    onTap: () => _openStudent(student),
                    trailing: AppStatusChip(
                      label: l10n.translate(
                        student.isLeft ? 'admin_left' : 'admin_current',
                      ),
                      positive: !student.isLeft,
                    ),
                  ),
              ],
            ),
            if (provider.hasMore) ...[
              SizedBox(height: 12.h),
              CustomButton(
                key: const ValueKey('admin_students_load_more'),
                text: l10n.translate('admin_load_more'),
                isOutlined: true,
                isLoading: provider.isLoadingMore,
                onPressed: provider.loadMore,
              ),
            ],
          ],
        ),
      ),
    );
  }

  String? _studentSubtitle(AppLocalizations l10n, AdminStudent student) {
    final parts = [
      if (student.displayId.trim().isNotEmpty)
        '${l10n.translate('admin_student_id')} ${student.displayId.trim()}',
      if ((student.className ?? '').trim().isNotEmpty)
        student.className!.trim(),
      if ((student.rollNo ?? '').trim().isNotEmpty)
        '${l10n.translate('roll')} ${student.rollNo!.trim()}',
      if ((student.sessionName ?? '').trim().isNotEmpty)
        student.sessionName!.trim(),
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  Widget _admissionsSection(BuildContext context, AppLocalizations l10n) {
    final provider = context.watch<AdminAdmissionsProvider>();
    final canCreate = canManageStudents(_policy, AdminAction.create);
    final canEdit = canManageStudents(_policy, AdminAction.edit);
    if (canCreate) {
      return Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 8.h),
            child: CustomButton(
              key: const ValueKey('admin_admit_student_button'),
              text: l10n.translate('admin_admit_student'),
              icon: Icons.person_add_alt_1_outlined,
              height: 44.h,
              onPressed: _openAdmissionCreate,
            ),
          ),
          Expanded(
            child: _admissionsList(
              context,
              l10n,
              provider,
              canCreate: canCreate,
              canEdit: canEdit,
            ),
          ),
        ],
      );
    }
    return _admissionsList(
      context,
      l10n,
      provider,
      canCreate: canCreate,
      canEdit: canEdit,
    );
  }

  Widget _admissionsList(
    BuildContext context,
    AppLocalizations l10n,
    AdminAdmissionsProvider provider, {
    required bool canCreate,
    required bool canEdit,
  }) {
    if (provider.isLoading && provider.admissions.isEmpty) {
      return Center(child: LoadingShimmer.list());
    }
    if ((provider.hasError || provider.isForbidden) &&
        provider.admissions.isEmpty) {
      return ErrorState(
        message: localizeAdminError(
          context,
          provider.errorMessage ?? l10n.translate('admin_unexpected_error'),
        ),
        onRetry: provider.retry,
      );
    }
    if (provider.admissions.isEmpty) {
      return AppRefreshable(
        onRefresh: provider.refresh,
        child: EmptyState(
          message: l10n.translate('admin_no_admissions'),
          subMessage: l10n.translate('admin_no_admissions_hint'),
          icon: Icons.receipt_long_outlined,
          actionLabel: canCreate ? l10n.translate('admin_admit_student') : null,
          onAction: canCreate ? _openAdmissionCreate : null,
        ),
      );
    }
    return AppRefreshable(
      onRefresh: provider.refresh,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
        child: Column(
          children: [
            if (provider.hasError) ...[
              _inlineError(
                context,
                l10n,
                provider.errorMessage,
                provider.retry,
              ),
              SizedBox(height: 8.h),
            ],
            AppGroupedCard(
              children: [
                for (final admission in provider.admissions)
                  AppListRow(
                    key: ValueKey('admin_admission_${admission.id}'),
                    icon: Icons.receipt_long_outlined,
                    title: admission.studentName?.trim().isNotEmpty == true
                        ? admission.studentName!.trim()
                        : '#${admission.studentId ?? admission.id}',
                    subtitle: _admissionSubtitle(l10n, admission),
                    onTap: () => _openAdmissionReceipt(admission.id),
                    trailing: _policy.canSeeFinance
                        ? Text(
                            adminMoney(admission.totalAmount),
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
            if (provider.hasMore) ...[
              SizedBox(height: 12.h),
              CustomButton(
                key: const ValueKey('admin_admissions_load_more'),
                text: l10n.translate('admin_load_more'),
                isOutlined: true,
                isLoading: provider.isLoadingMore,
                onPressed: provider.loadMore,
              ),
            ],
          ],
        ),
      ),
    );
  }

  String? _admissionSubtitle(AppLocalizations l10n, AdminAdmission admission) {
    final parts = [
      if ((admission.className ?? '').trim().isNotEmpty)
        admission.className!.trim(),
      if ((admission.rollNo ?? '').trim().isNotEmpty)
        '${l10n.translate('roll')} ${admission.rollNo!.trim()}',
      if (adminDateDisplay(admission.admissionDate).isNotEmpty)
        adminDateDisplay(admission.admissionDate),
      if (_policy.canSeeFinance && admission.feeItems.isNotEmpty)
        '${admission.feeItems.length} ${l10n.translate('admin_fee_items')}',
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  Widget _parentsSection(BuildContext context, AppLocalizations l10n) {
    final provider = context.watch<AdminParentsProvider>();
    final canCreate = canManageParents(_policy, AdminAction.create);
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 8.h),
          child: AppSearchField(
            controller: _parentSearchController,
            hintText: l10n.translate('admin_search_parent_hint'),
            onChanged: _onParentSearchChanged,
            onClear: () => _onParentSearchChanged(''),
            isBusy: provider.isLoading,
          ),
        ),
        if (canCreate) ...[
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 2.h, 16.w, 8.h),
            child: CustomButton(
              key: const ValueKey('admin_add_parent_button'),
              text: l10n.translate('admin_add_parent'),
              icon: Icons.person_add_alt_1_outlined,
              height: 44.h,
              onPressed: _openParentCreate,
            ),
          ),
        ],
        Expanded(
          child: _parentsList(context, l10n, provider, canCreate: canCreate),
        ),
      ],
    );
  }

  Widget _parentsList(
    BuildContext context,
    AppLocalizations l10n,
    AdminParentsProvider provider, {
    required bool canCreate,
  }) {
    if (provider.isLoading && provider.parents.isEmpty) {
      return Center(child: LoadingShimmer.list());
    }
    if ((provider.hasError || provider.isForbidden) &&
        provider.parents.isEmpty) {
      return ErrorState(
        message: localizeAdminError(
          context,
          provider.errorMessage ?? l10n.translate('admin_unexpected_error'),
        ),
        onRetry: provider.retry,
      );
    }
    if (provider.parents.isEmpty) {
      return AppRefreshable(
        onRefresh: provider.refresh,
        child: EmptyState(
          message: l10n.translate('admin_no_parents'),
          subMessage: l10n.translate('admin_no_parents_hint'),
          icon: Icons.family_restroom_outlined,
          actionLabel: canCreate ? l10n.translate('admin_add_parent') : null,
          onAction: canCreate ? _openParentCreate : null,
        ),
      );
    }
    if (provider.filteredParents.isEmpty) {
      return AppRefreshable(
        onRefresh: provider.refresh,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
          child: Column(
            children: [
              EmptyState(
                message: l10n.translate('no_results_found'),
                subMessage: l10n.translate('try_different_keywords'),
                icon: Icons.search_off_rounded,
              ),
              if (provider.hasMore) ...[
                SizedBox(height: 12.h),
                CustomButton(
                  key: const ValueKey('admin_parents_load_more'),
                  text: l10n.translate('admin_load_more'),
                  isOutlined: true,
                  isLoading: provider.isLoadingMore,
                  onPressed: provider.loadMore,
                ),
              ],
            ],
          ),
        ),
      );
    }
    return AppRefreshable(
      onRefresh: provider.refresh,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
        child: Column(
          children: [
            if (provider.hasError) ...[
              _inlineError(
                context,
                l10n,
                provider.errorMessage,
                provider.retry,
              ),
              SizedBox(height: 8.h),
            ],
            AppGroupedCard(
              children: [
                for (final parent in provider.filteredParents)
                  AppListRow(
                    key: ValueKey('admin_parent_${parent.id}'),
                    icon: Icons.family_restroom_outlined,
                    title: parent.displayName.trim().isEmpty
                        ? parent.displayId
                        : parent.displayName.trim(),
                    subtitle: _parentSubtitle(parent),
                    onTap: () => _openParent(parent.id),
                  ),
              ],
            ),
            if (provider.hasMore) ...[
              SizedBox(height: 12.h),
              CustomButton(
                key: const ValueKey('admin_parents_load_more'),
                text: l10n.translate('admin_load_more'),
                isOutlined: true,
                isLoading: provider.isLoadingMore,
                onPressed: provider.loadMore,
              ),
            ],
          ],
        ),
      ),
    );
  }

  String? _parentSubtitle(AdminParent parent) {
    final parts = [
      if (parent.displayId.trim().isNotEmpty) parent.displayId.trim(),
      if ((parent.phone ?? '').trim().isNotEmpty) parent.phone!.trim(),
      if ((parent.email ?? '').trim().isNotEmpty) parent.email!.trim(),
      if ((parent.address ?? '').trim().isNotEmpty) parent.address!.trim(),
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  Widget _inlineError(
    BuildContext context,
    AppLocalizations l10n,
    String? message,
    VoidCallback onRetry,
  ) {
    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 8.h, 4.w, 8.h),
      decoration: BoxDecoration(
        color: AppColors.warningContainerOf(context),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              localizeAdminError(
                context,
                message ?? l10n.translate('admin_unexpected_error'),
              ),
              style: TextStyle(
                fontSize: 12.sp,
                color: AppColors.onWarningContainerOf(context),
              ),
            ),
          ),
          TextButton(onPressed: onRetry, child: Text(l10n.translate('retry'))),
        ],
      ),
    );
  }
}
