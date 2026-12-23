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
import '../../../../shared/widgets/app_surface_dropdown.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../data/services/admin_parents_service.dart';
import '../../data/services/admin_students_service.dart';
import '../../models/admin_admission.dart';
import '../../models/admin_form_models.dart';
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
import '../widgets/admin_list_ui.dart';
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
  final _studentSearchFocus = FocusNode();
  final _parentSearchFocus = FocusNode();
  Timer? _studentSearchDebounce;
  String _section = 'students';
  bool _showSearch = false;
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
    _selectRequestedSection();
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
      // Apply the requested section before this update is painted.
      _selectRequestedSection();
      WidgetsBinding.instance.addPostFrameCallback((_) => _applyNavigation());
    }
  }

  /// Selects the section named by the current navigation request so the first
  /// frame already shows that section.
  void _selectRequestedSection() {
    final request = widget.navigationRequest;
    if (request == null || request.tab != 'students') return;
    final section = request.section;
    if (section == null || section == _section) return;
    if (section != 'students' &&
        section != 'admissions' &&
        section != 'parents') {
      return;
    }
    _section = section;
    if (section == 'admissions') _showSearch = false;
  }

  void _applyNavigation() {
    final request = widget.navigationRequest;
    if (!mounted || request == null || request.sequence == _handledNavigation) {
      return;
    }
    _handledNavigation = request.sequence;
    if (request.refreshLists) {
      _studentsProvider.refresh();
      _admissionsProvider.refresh();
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
    _studentSearchFocus.dispose();
    _parentSearchFocus.dispose();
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

  void _toggleSearch(String activeSection) {
    if (activeSection != 'students' && activeSection != 'parents') return;
    final next = !_showSearch;
    setState(() => _showSearch = next);
    if (!next) {
      FocusScope.of(context).unfocus();
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final focus = activeSection == 'students'
          ? _studentSearchFocus
          : _parentSearchFocus;
      focus.requestFocus();
    });
  }

  Future<void> _openFilters(
    AppLocalizations l10n,
    String activeSection,
    List<String> sections,
  ) async {
    final provider = _studentsProvider;
    final result = await guardAdminBottomSheet(
      () => showModalBottomSheet<_StudentsFilterResult>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.surfaceOf(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        builder: (_) => _AdminStudentsFilterSheet(
          sections: sections,
          initialSection: activeSection,
          initialStatus: provider.status,
          initialClassId: provider.classId,
          classOptions: provider.classOptions,
        ),
      ),
    );
    if (result == null || !mounted) return;
    final sectionChanged = result.section != activeSection;
    if (sectionChanged) {
      setState(() {
        _section = result.section;
        if (result.section == 'admissions') _showSearch = false;
      });
      FocusScope.of(context).unfocus();
    }
    if (result.section == 'students') {
      await provider.updateFilters(
        status: result.status,
        classId: result.classId,
      );
    }
  }

  String _sectionTitle(AppLocalizations l10n, String section) {
    if (section == 'students') return l10n.translate('students');
    if (section == 'admissions') return l10n.translate('admin_admissions');
    return l10n.translate('parents');
  }

  Widget _searchBar(AppLocalizations l10n, String activeSection) {
    final supportsSearch =
        activeSection == 'students' || activeSection == 'parents';
    return AdminCollapsibleSearch(
      visible: _showSearch && supportsSearch,
      controller: activeSection == 'students'
          ? _studentSearchController
          : _parentSearchController,
      focusNode: activeSection == 'students'
          ? _studentSearchFocus
          : _parentSearchFocus,
      hintText: activeSection == 'students'
          ? l10n.translate('admin_search_students')
          : l10n.translate('admin_search_parent_hint'),
      onChanged: activeSection == 'students'
          ? _onStudentSearchChanged
          : _onParentSearchChanged,
      isBusy: activeSection == 'students' && _studentsProvider.isLoading,
    );
  }

  Widget _filterAction(
    BuildContext context,
    AppLocalizations l10n,
    String activeSection,
    List<String> sections,
  ) {
    final hasActiveFilters =
        activeSection == 'students' &&
        (_studentsProvider.status != 'current' ||
            _studentsProvider.classId != null);
    return AdminFilterButton(
      key: const ValueKey('admin_students_filter_button'),
      tooltip: l10n.translate('admin_filters'),
      active: hasActiveFilters,
      onTap: () => _openFilters(l10n, activeSection, sections),
    );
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
          final canCreateStudent = canManageStudents(
            policy,
            AdminAction.create,
          );
          final canCreateParent = canManageParents(policy, AdminAction.create);
          final sections = <String>[
            if (canViewStudents) 'students',
            if (canViewStudents) 'admissions',
            if (canViewParents) 'parents',
          ];
          final activeSection = sections.contains(_section)
              ? _section
              : (sections.isEmpty ? '' : sections.first);
          final supportsSearch =
              activeSection == 'students' || activeSection == 'parents';

          Widget body;
          if (sections.isEmpty) {
            body = ErrorState(
              message: l10n.translate('admin_permission_denied'),
              icon: Icons.lock_outline_rounded,
            );
          } else if (activeSection == 'students') {
            body = _studentsSection(context, l10n);
          } else if (activeSection == 'admissions') {
            body = _admissionsSection(context, l10n);
          } else {
            body = _parentsSection(context, l10n);
          }

          Widget? fab;
          if (activeSection == 'students' || activeSection == 'admissions') {
            if (canCreateStudent) {
              fab = AdminCircularFab(
                key: const ValueKey('admin_admit_student_button'),
                tooltip: l10n.translate('admin_admit_student'),
                onPressed: _openAdmissionCreate,
              );
            }
          } else if (activeSection == 'parents' && canCreateParent) {
            fab = AdminCircularFab(
              key: const ValueKey('admin_add_parent_button'),
              tooltip: l10n.translate('admin_add_parent'),
              onPressed: _openParentCreate,
            );
          }

          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            floatingActionButton: fab,
            body: Column(
              children: [
                CustomAppBar(
                  title: _sectionTitle(l10n, activeSection),
                  subtitle: l10n.translate('admin_students_subtitle'),
                  showBackButton: false,
                  leading: AdminDrawerScope.maybeOf(context) == null
                      ? null
                      : const AdminMenuButton(),
                  actions: [
                    if (supportsSearch)
                      AppBarCircleButton(
                        key: const ValueKey('admin_students_search_button'),
                        icon: _showSearch
                            ? Icons.close_rounded
                            : Icons.search_rounded,
                        tooltip: l10n.translate('admin_search'),
                        onTap: () => _toggleSearch(activeSection),
                      ),
                    if (sections.length > 1 || activeSection == 'students')
                      _filterAction(context, l10n, activeSection, sections),
                  ],
                ),
                if (sections.isNotEmpty) _searchBar(l10n, activeSection),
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
    return _studentsList(context, l10n, provider);
  }

  Widget _studentsList(
    BuildContext context,
    AppLocalizations l10n,
    AdminStudentsProvider provider,
  ) {
    if ((provider.isLoading || !provider.isInitialized) &&
        provider.students.isEmpty) {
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
        ),
      );
    }
    return AppRefreshable(
      onRefresh: provider.refresh,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 96.h),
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

  /// Student ID stays on its own line, and the class shares the next line
  /// with the roll and session.
  String? _studentSubtitle(AppLocalizations l10n, AdminStudent student) {
    final studentId = student.displayId.trim().isNotEmpty
        ? '${l10n.translate('admin_student_id')} ${student.displayId.trim()}'
        : '';
    final classDetails = [
      if ((student.className ?? '').trim().isNotEmpty)
        student.className!.trim(),
      if ((student.rollNo ?? '').trim().isNotEmpty)
        '${l10n.translate('roll')} ${student.rollNo!.trim()}',
      if ((student.sessionName ?? '').trim().isNotEmpty)
        student.sessionName!.trim(),
    ];
    final lines = [
      if (studentId.isNotEmpty) studentId,
      if (classDetails.isNotEmpty) classDetails.join(' · '),
    ];
    return lines.isEmpty ? null : lines.join('\n');
  }

  Widget _admissionsSection(BuildContext context, AppLocalizations l10n) {
    final provider = context.watch<AdminAdmissionsProvider>();
    return _admissionsList(context, l10n, provider);
  }

  Widget _admissionsList(
    BuildContext context,
    AppLocalizations l10n,
    AdminAdmissionsProvider provider,
  ) {
    if ((provider.isLoading || !provider.isInitialized) &&
        provider.admissions.isEmpty) {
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
        ),
      );
    }
    return AppRefreshable(
      onRefresh: provider.refresh,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 96.h),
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
    return _parentsList(context, l10n, provider);
  }

  Widget _parentsList(
    BuildContext context,
    AppLocalizations l10n,
    AdminParentsProvider provider,
  ) {
    if ((provider.isLoading || !provider.isInitialized) &&
        provider.parents.isEmpty) {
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
        ),
      );
    }
    if (provider.filteredParents.isEmpty) {
      return AppRefreshable(
        onRefresh: provider.refresh,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 96.h),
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
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 96.h),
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
                    trailing: (parent.phone ?? '').trim().isEmpty
                        ? null
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: l10n.translate('admin_call_parent'),
                                onPressed: () => openAdminPhone(
                                  context,
                                  parent.phone,
                                  l10n.translate('admin_call_unavailable'),
                                  l10n.translate('admin_call_failed'),
                                ),
                                icon: const Icon(Icons.call_outlined),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.mutedOf(context),
                              ),
                            ],
                          ),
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

class _StudentsFilterResult {
  final String section;
  final String status;
  final String? classId;

  const _StudentsFilterResult({
    required this.section,
    required this.status,
    this.classId,
  });
}

class _AdminStudentsFilterSheet extends StatefulWidget {
  final List<String> sections;
  final String initialSection;
  final String initialStatus;
  final String? initialClassId;
  final List<AdminOption> classOptions;

  const _AdminStudentsFilterSheet({
    required this.sections,
    required this.initialSection,
    required this.initialStatus,
    required this.initialClassId,
    required this.classOptions,
  });

  @override
  State<_AdminStudentsFilterSheet> createState() =>
      _AdminStudentsFilterSheetState();
}

class _AdminStudentsFilterSheetState extends State<_AdminStudentsFilterSheet> {
  late String _section;
  late String _status;
  String? _classId;

  @override
  void initState() {
    super.initState();
    _section = widget.initialSection;
    _status = widget.initialStatus;
    _classId = widget.initialClassId;
  }

  String _sectionLabel(AppLocalizations l10n, String section) {
    if (section == 'students') return l10n.translate('students');
    if (section == 'admissions') return l10n.translate('admin_admissions');
    return l10n.translate('parents');
  }

  Widget _heading(BuildContext context, String label) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 12.sp,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
        color: AppColors.mutedOf(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasStudentFilters = _status != 'current' || _classId != null;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 20.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppColors.borderOf(context),
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                Container(
                  width: 36.w,
                  height: 36.w,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(
                    Icons.tune_rounded,
                    size: 18.sp,
                    color: AppColors.primary,
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    l10n.translate('admin_filters'),
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.inkOf(context),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.translate('close'),
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(
                    Icons.close_rounded,
                    size: 20.sp,
                    color: AppColors.mutedOf(context),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            if (widget.sections.length > 1) ...[
              _heading(context, l10n.translate('admin_filter_section')),
              SizedBox(height: 8.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: [
                  for (final section in widget.sections)
                    AppFilterChip(
                      key: ValueKey('admin_filter_section_$section'),
                      label: _sectionLabel(l10n, section),
                      selected: _section == section,
                      onTap: () => setState(() => _section = section),
                    ),
                ],
              ),
              SizedBox(height: 18.h),
            ],
            if (_section == 'students') ...[
              _heading(context, l10n.translate('admin_status')),
              SizedBox(height: 8.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: [
                  AppFilterChip(
                    key: const ValueKey('admin_filter_status_current'),
                    label: l10n.translate('admin_current'),
                    selected: _status == 'current',
                    onTap: () => setState(() => _status = 'current'),
                  ),
                  AppFilterChip(
                    key: const ValueKey('admin_filter_status_left'),
                    label: l10n.translate('admin_left'),
                    selected: _status == 'left',
                    onTap: () => setState(() => _status = 'left'),
                  ),
                ],
              ),
              SizedBox(height: 18.h),
              _heading(context, l10n.translate('admin_class_batch')),
              SizedBox(height: 8.h),
              AppSurfaceDropdown<String>(
                value: _classId ?? '',
                hint: l10n.translate('admin_all_class_batches'),
                items: [
                  DropdownMenuItem(
                    value: '',
                    child: Text(l10n.translate('admin_all_class_batches')),
                  ),
                  for (final option in widget.classOptions)
                    DropdownMenuItem(
                      value: option.id,
                      child: Text(
                        option.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) => setState(() {
                  final normalized = (value ?? '').trim();
                  _classId = normalized.isEmpty ? null : normalized;
                }),
              ),
              SizedBox(height: 22.h),
            ],
            if (_section == 'students' && hasStudentFilters) ...[
              CustomButton(
                key: const ValueKey('admin_clear_filters_button'),
                text: l10n.translate('admin_clear_filters'),
                isOutlined: true,
                height: 48.h,
                onPressed: () => setState(() {
                  _status = 'current';
                  _classId = null;
                }),
              ),
              SizedBox(height: 10.h),
            ],
            CustomButton(
              key: const ValueKey('admin_apply_filters_button'),
              text: l10n.translate('admin_apply_filters'),
              height: 48.h,
              onPressed: () => Navigator.of(context).pop(
                _StudentsFilterResult(
                  section: _section,
                  status: _status,
                  classId: _classId,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
