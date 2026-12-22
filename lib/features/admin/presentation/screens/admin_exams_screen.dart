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
import '../widgets/admin_form_widgets.dart';
import '../widgets/admin_list_ui.dart';
import 'admin_results_screen.dart';

class AdminExamsScreen extends StatefulWidget {
  final AdminSession session;
  final AdminV1Service? service;

  const AdminExamsScreen({super.key, required this.session, this.service});

  @override
  State<AdminExamsScreen> createState() => _AdminExamsScreenState();
}

class _AdminExamsScreenState extends State<AdminExamsScreen> {
  late final AdminV1Service _service;
  bool _loading = true;
  bool _forbidden = false;
  String? _error;
  List<AdminExam> _exams = const [];

  AdminAccessPolicy get _policy => AdminAccessPolicy(widget.session);
  bool _can(AdminAction action) => canViewAdminExams(_policy, action);

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AdminV1Service();
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
      _forbidden = false;
    });
    try {
      final exams = await _service.getExams();
      if (!mounted) return;
      setState(() {
        _exams = exams;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _forbidden = isAdminApiForbidden(error);
        _error = adminErrorText(error);
        _loading = false;
      });
    }
  }

  Future<void> _editExam([AdminExam? exam]) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: exam?.name ?? '');
    var isActive = exam?.isActive ?? true;
    final saved = await guardAdminBottomSheet(
      () => showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        builder: (sheetContext) => StatefulBuilder(
          builder: (sheetContext, setSheetState) {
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
                    l10n.translate(
                      exam == null ? 'admin_new_exam' : 'admin_edit_exam',
                    ),
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.inkOf(sheetContext),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  TextField(
                    controller: controller,
                    autofocus: true,
                    decoration: InputDecoration(
                      labelText: l10n.translate('admin_exam_name'),
                    ),
                  ),
                  if (exam != null) ...[
                    SizedBox(height: 8.h),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.translate('admin_active')),
                      value: isActive,
                      onChanged: (value) =>
                          setSheetState(() => isActive = value),
                    ),
                  ],
                  SizedBox(height: 16.h),
                  FilledButton(
                    onPressed: () {
                      if (controller.text.trim().isEmpty) return;
                      Navigator.of(sheetContext).pop(true);
                    },
                    child: Text(l10n.translate('save')),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
    final name = controller.text.trim();
    controller.dispose();
    if (saved != true || !mounted) return;
    try {
      if (exam == null) {
        await _service.createExam(name);
      } else {
        await _service.updateExam(exam.id, name: name, isActive: isActive);
      }
      if (!mounted) return;
      showAdminSnack(
        context,
        l10n.translate(
          exam == null ? 'admin_exam_created' : 'admin_exam_updated',
        ),
      );
      await _load();
    } catch (error) {
      if (!mounted) return;
      showAdminSnack(
        context,
        localizeAdminError(context, adminErrorText(error)),
      );
    }
  }

  Future<void> _openResults(AdminExam exam) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AdminResultsScreen(
          session: widget.session,
          exam: exam,
          service: _service,
        ),
      ),
    );
    if (!mounted) return;
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canCreate = _can(AdminAction.create);
    final canEdit = _can(AdminAction.edit);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      floatingActionButton: canCreate
          ? AdminCircularFab(
              key: const ValueKey('admin_exams_add_button'),
              tooltip: l10n.translate('admin_new_exam'),
              onPressed: () => _editExam(),
            )
          : null,
      body: Column(
        children: [
          CustomAppBar(title: l10n.translate('admin_exams_results')),
          Expanded(
            child: AdminAsyncBody(
              loading: _loading,
              hasData: _exams.isNotEmpty,
              forbidden: _forbidden,
              error: _error,
              empty: _exams.isEmpty,
              emptyMessage: l10n.translate('admin_no_exams'),
              emptyIcon: Icons.fact_check_outlined,
              onRetry: _load,
              child: AppRefreshable(
                onRefresh: _load,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 96.h),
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
                        for (final exam in _exams)
                          AppListRow(
                            icon: Icons.fact_check_outlined,
                            title: exam.name.isEmpty
                                ? l10n.translate('not_available')
                                : exam.name,
                            subtitle: exam.isActive
                                ? null
                                : l10n.translate('admin_inactive'),
                            trailing: canEdit
                                ? IconButton(
                                    tooltip: l10n.translate('admin_edit_exam'),
                                    onPressed: () => _editExam(exam),
                                    icon: const Icon(Icons.edit_outlined),
                                  )
                                : null,
                            onTap: () => _openResults(exam),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
