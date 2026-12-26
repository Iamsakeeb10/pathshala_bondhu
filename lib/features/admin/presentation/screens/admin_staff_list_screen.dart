import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../data/services/admin_v1_service.dart';
import '../../models/admin_session.dart';
import '../../models/admin_v1_models.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_error_utils.dart';
import '../../utils/admin_v1_access.dart';
import '../widgets/admin_daily_widgets.dart';
import 'admin_teacher_form_screen.dart';
import '../widgets/admin_form_widgets.dart';
import '../widgets/admin_list_ui.dart';

enum AdminStaffKind { teacher, employee }

class AdminStaffListScreen extends StatefulWidget {
  final AdminSession session;
  final AdminStaffKind kind;
  final AdminV1Service? service;

  const AdminStaffListScreen({
    super.key,
    required this.session,
    required this.kind,
    this.service,
  });

  @override
  State<AdminStaffListScreen> createState() => _AdminStaffListScreenState();
}

class _AdminStaffListScreenState extends State<AdminStaffListScreen> {
  late final AdminV1Service _service;
  final TextEditingController _search = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  bool _showSearch = false;
  bool _loading = true;
  bool _loadingMore = false;
  bool _forbidden = false;
  String? _error;
  String? _moreError;
  List<AdminPerson> _allItems = const [];
  List<AdminPerson> _items = const [];
  bool _hasMore = false;

  AdminAccessPolicy get _policy => AdminAccessPolicy(widget.session);
  bool get _isTeacher => widget.kind == AdminStaffKind.teacher;
  bool get _canView => _isTeacher
      ? canViewAdminTeachers(_policy, AdminAction.view)
      : canViewAdminEmployees(_policy, AdminAction.view);
  bool get _canCreateTeacher =>
      _isTeacher && canViewAdminTeachers(_policy, AdminAction.create);
  bool get _canEditTeacher =>
      _isTeacher && canViewAdminTeachers(_policy, AdminAction.edit);

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AdminV1Service();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    final next = !_showSearch;
    setState(() => _showSearch = next);
    if (!next) {
      FocusScope.of(context).unfocus();
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocus.requestFocus();
    });
  }

  Future<void> _load({bool more = false}) async {
    if (!_canView) {
      setState(() {
        _loading = false;
        _forbidden = true;
      });
      return;
    }
    if (!mounted) return;
    setState(() {
      if (more) {
        _loadingMore = true;
        _moreError = null;
      } else {
        _loading = true;
        _error = null;
        _forbidden = false;
      }
    });
    try {
      if (more && _allItems.isNotEmpty) {
        if (!mounted) return;
        setState(() {
          _loadingMore = false;
          _loading = false;
          _hasMore = false;
          _applyFilter();
        });
        return;
      }
      final loaded = <AdminPerson>[];
      var pageNumber = 1;
      var hasMore = true;
      while (hasMore && pageNumber <= 50) {
        final AdminPage<AdminPerson> page = _isTeacher
            ? await _service.getTeachers(page: pageNumber)
            : await _service.getEmployees(page: pageNumber);
        loaded.addAll(page.items);
        hasMore =
            page.hasMore && page.items.isNotEmpty && page.page >= pageNumber;
        pageNumber++;
      }
      if (!mounted) return;
      setState(() {
        _allItems = loaded;
        _hasMore = false;
        _loading = false;
        _loadingMore = false;
        _applyFilter();
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        if (more) {
          _moreError = adminErrorText(error);
        } else {
          _forbidden = isAdminApiForbidden(error);
          _error = adminErrorText(error);
        }
        _loading = false;
        _loadingMore = false;
      });
    }
  }

  void _applyFilter() {
    final query = _search.text.trim().toLowerCase();
    if (query.isEmpty) {
      _items = _allItems;
      return;
    }
    _items = _allItems
        .where(
          (person) => [
            person.name,
            person.id,
            person.designation ?? '',
            person.department ?? '',
            person.email ?? '',
            person.phone ?? '',
            person.joiningDate ?? '',
          ].join(' ').toLowerCase().contains(query),
        )
        .toList(growable: false);
  }

  Future<AdminPerson> _loadPersonDetail(AdminPerson person) async {
    try {
      final detail = _isTeacher
          ? await _service.getTeacher(person.id)
          : await _service.getEmployee(person.id);
      if (detail.name.trim().isEmpty && person.name.trim().isNotEmpty) {
        return person;
      }
      return detail;
    } catch (_) {
      return person;
    }
  }

  Future<void> _openDetail(AdminPerson person) async {
    await guardAdminBottomSheet(
      () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => AdminAsyncSheet<AdminPerson>(
          initialData: person,
          load: () => _loadPersonDetail(person),
          builder: (sheetContext, detail) {
            final l10n = AppLocalizations.of(sheetContext)!;
            final rows = <(String, String)>[
              (l10n.translate('admin_name'), detail.name),
              if ((detail.designation ?? '').trim().isNotEmpty)
                (
                  l10n.translate('admin_designation'),
                  detail.designation!.trim(),
                ),
              if ((detail.department ?? '').trim().isNotEmpty)
                (l10n.translate('admin_department'), detail.department!.trim()),
              if ((detail.raw['specialization'] ?? '')
                  .toString()
                  .trim()
                  .isNotEmpty)
                (
                  l10n.translate('specialization'),
                  detail.raw['specialization'].toString().trim(),
                ),
              if ((detail.email ?? '').trim().isNotEmpty)
                (l10n.translate('admin_email'), detail.email!.trim()),
              if ((detail.phone ?? '').trim().isNotEmpty)
                (l10n.translate('admin_phone'), detail.phone!.trim()),
              if ((detail.joiningDate ?? '').trim().isNotEmpty)
                (
                  l10n.translate('admin_joining_date'),
                  adminDateDisplay(detail.joiningDate),
                ),
              if ((detail.raw['bio'] ?? '').toString().trim().isNotEmpty)
                (
                  l10n.translate('admin_bio_optional'),
                  detail.raw['bio'].toString().trim(),
                ),
              if (detail.salary != null && detail.salary! > 0)
                (
                  l10n.translate('admin_salary'),
                  widget.session.canSeeFinance
                      ? adminMoney(detail.salary!)
                      : '—',
                ),
            ];
            return Padding(
              padding: EdgeInsets.fromLTRB(
                16.w,
                16.h,
                16.w,
                MediaQuery.of(sheetContext).viewInsets.bottom + 24.h,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    detail.name.isEmpty
                        ? l10n.translate('not_available')
                        : detail.name,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.inkOf(sheetContext),
                    ),
                  ),
                  SizedBox(height: 12.h),
                  for (final row in rows)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 6.h),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 110.w,
                            child: Text(
                              row.$1,
                              style: TextStyle(
                                fontSize: 13.sp,
                                color: AppColors.mutedOf(sheetContext),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              row.$2.isEmpty ? '—' : row.$2,
                              style: TextStyle(
                                fontSize: 13.sp,
                                color: AppColors.inkOf(sheetContext),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if ((detail.phone ?? '').trim().isNotEmpty) ...[
                    SizedBox(height: 12.h),
                    FilledButton.icon(
                      onPressed: () => openAdminPhone(
                        sheetContext,
                        detail.phone,
                        l10n.translate('admin_phone_unavailable'),
                        l10n.translate('admin_phone_failed'),
                      ),
                      icon: const Icon(Icons.call_outlined),
                      label: Text(l10n.translate('admin_call')),
                    ),
                  ],
                  if (_canEditTeacher) ...[
                    SizedBox(height: 12.h),
                    OutlinedButton.icon(
                      onPressed: () async {
                        Navigator.of(sheetContext).pop();
                        final changed = await Navigator.of(context).push<bool>(
                          MaterialPageRoute(
                            builder: (_) => AdminTeacherFormScreen(
                              session: widget.session,
                              service: _service,
                              teacherId: person.id,
                            ),
                          ),
                        );
                        if (changed == true && mounted) await _load();
                      },
                      icon: const Icon(Icons.edit_outlined),
                      label: Text(l10n.translate('admin_edit_teacher')),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _addTeacher() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            AdminTeacherFormScreen(session: widget.session, service: _service),
      ),
    );
    if (created == true && mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = _isTeacher
        ? l10n.translate('admin_teachers')
        : l10n.translate('admin_employees');
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      floatingActionButton: _canCreateTeacher
          ? AdminCircularFab(
              key: const ValueKey('admin_teachers_add_button'),
              tooltip: l10n.translate('admin_add_teacher'),
              onPressed: _addTeacher,
            )
          : null,
      body: Column(
        children: [
          CustomAppBar(
            title: title,
            actions: [
              AppBarCircleButton(
                key: const ValueKey('admin_staff_search_button'),
                icon: _showSearch ? Icons.close_rounded : Icons.search_rounded,
                tooltip: l10n.translate('admin_search'),
                onTap: _toggleSearch,
              ),
            ],
          ),
          AdminCollapsibleSearch(
            visible: _showSearch,
            controller: _search,
            focusNode: _searchFocus,
            hintText: l10n.translate('admin_search'),
            padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 4.h),
            onChanged: (_) => setState(_applyFilter),
          ),
          Expanded(
            child: AdminAsyncBody(
              loading: _loading,
              hasData: _items.isNotEmpty,
              forbidden: _forbidden,
              error: _error,
              empty: _items.isEmpty,
              emptyMessage: _isTeacher
                  ? l10n.translate('admin_no_teachers')
                  : l10n.translate('admin_no_employees'),
              emptyIcon: Icons.badge_outlined,
              onRetry: _load,
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (notification.metrics.extentAfter < 200 &&
                      _hasMore &&
                      !_loadingMore &&
                      _moreError == null) {
                    _load(more: true);
                  }
                  return false;
                },
                child: AppRefreshable(
                  onRefresh: _load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 32.h),
                    children: [
                      if (_error != null)
                        Padding(
                          padding: EdgeInsets.only(bottom: 8.h),
                          child: AdminInlineBanner(
                            message: localizeAdminError(context, _error),
                            onRetry: _load,
                          ),
                        ),
                      AppGroupedCard(
                        children: [
                          for (final person in _items)
                            AppListRow(
                              icon: _isTeacher
                                  ? Icons.school_outlined
                                  : Icons.badge_outlined,
                              title: person.name.isEmpty
                                  ? l10n.translate('not_available')
                                  : person.name,
                              subtitle: [
                                if ((person.designation ?? '')
                                    .trim()
                                    .isNotEmpty)
                                  person.designation!.trim(),
                                if ((person.phone ?? '').trim().isNotEmpty)
                                  person.phone!.trim(),
                                if ((person.email ?? '').trim().isNotEmpty)
                                  person.email!.trim(),
                                if (!_isTeacher &&
                                    (person.joiningDate ?? '')
                                        .trim()
                                        .isNotEmpty)
                                  adminDateDisplay(person.joiningDate),
                                if (!_isTeacher &&
                                    person.salary != null &&
                                    person.salary! > 0)
                                  widget.session.canSeeFinance
                                      ? adminMoney(person.salary!)
                                      : '—',
                              ].join(' · '),
                              onTap: () => _openDetail(person),
                              trailing: (person.phone ?? '').trim().isEmpty
                                  ? null
                                  : Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          tooltip: l10n.translate('admin_call'),
                                          onPressed: () => openAdminPhone(
                                            context,
                                            person.phone,
                                            l10n.translate(
                                              'admin_phone_unavailable',
                                            ),
                                            l10n.translate(
                                              'admin_phone_failed',
                                            ),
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
                      AdminLoadMoreFooter(
                        loading: _loadingMore,
                        error: _moreError,
                        hasMore: _hasMore,
                        onLoadMore: () => _load(more: true),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
