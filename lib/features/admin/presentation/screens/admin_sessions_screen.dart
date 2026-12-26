import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/widgets/app_filter_chip.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../data/services/admin_v1_service.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../models/admin_session.dart';
import '../../models/admin_v1_models.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_error_utils.dart';
import '../../utils/admin_v1_access.dart';
import '../widgets/admin_daily_widgets.dart';
import '../widgets/admin_form_widgets.dart';
import '../widgets/admin_list_ui.dart';

class AdminSessionsScreen extends StatefulWidget {
  final AdminSession session;
  final AdminV1Service? service;

  const AdminSessionsScreen({super.key, required this.session, this.service});

  @override
  State<AdminSessionsScreen> createState() => _AdminSessionsScreenState();
}

class _AdminSessionsScreenState extends State<AdminSessionsScreen> {
  late final AdminV1Service _service;
  bool _loading = true;
  bool _forbidden = false;
  String? _error;
  List<AdminAcademicSession> _sessions = const [];

  AdminAccessPolicy get _policy => AdminAccessPolicy(widget.session);
  bool _can(AdminAction action) => canViewAdminSessions(_policy, action);

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AdminV1Service();
    _load();
  }

  Future<void> _load() async {
    if (!_can(AdminAction.view)) {
      setState(() {
        _loading = false;
        _forbidden = true;
      });
      return;
    }
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
      _forbidden = false;
    });
    try {
      final sessions = await _service.getAcademicSessionRecords();
      if (!mounted) return;
      setState(() {
        _sessions = sessions;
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

  Future<void> _createSession() async {
    final l10n = AppLocalizations.of(context)!;
    if (!_can(AdminAction.create)) {
      showAdminSnack(context, l10n.translate('admin_permission_denied'));
      return;
    }
    final saved = await guardAdminBottomSheet(
      () => showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        builder: (_) => AdminAsyncSheet<bool>(
          load: () async {
            await _service.getAcademicSessionCreateOptions();
            return true;
          },
          closeOnError: true,
          onError: (error) {
            if (!mounted) return;
            showAdminSnack(
              context,
              localizeAdminError(context, adminErrorText(error)),
            );
          },
          builder: (_, _) => _SessionFormSheet(service: _service),
        ),
      ),
    );
    if (saved != true || !mounted) return;
    showAdminSnack(context, l10n.translate('admin_session_created'));
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canCreate = _can(AdminAction.create);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      floatingActionButton: canCreate
          ? AdminCircularFab(
              key: const ValueKey('admin_sessions_add_button'),
              tooltip: l10n.translate('admin_new_session'),
              onPressed: _createSession,
            )
          : null,
      body: Column(
        children: [
          CustomAppBar(title: l10n.translate('admin_sessions')),
          Expanded(
            child: AdminAsyncBody(
              loading: _loading,
              hasData: _sessions.isNotEmpty,
              forbidden: _forbidden,
              error: _error,
              empty: _sessions.isEmpty,
              emptyMessage: l10n.translate('admin_no_sessions_hint'),
              emptyIcon: Icons.event_available_outlined,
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
                    if (_sessions.isEmpty)
                      const SizedBox.shrink()
                    else
                      AppGroupedCard(
                        children: [
                          for (final item in _sessions)
                            AppListRow(
                              icon: Icons.event_available_outlined,
                              title: item.title.isEmpty
                                  ? l10n.translate('not_available')
                                  : item.title,
                              subtitle: item.isCurrent
                                  ? l10n.translate('admin_session_current')
                                  : null,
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

class _SessionFormSheet extends StatefulWidget {
  final AdminV1Service service;

  const _SessionFormSheet({required this.service});

  @override
  State<_SessionFormSheet> createState() => _SessionFormSheetState();
}

class _SessionFormSheetState extends State<_SessionFormSheet> {
  final _title = TextEditingController();
  bool _isCurrent = false;
  bool _saving = false;
  String? _error;
  Map<String, List<String>> _fieldErrors = const {};

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  String? _serverError(String field) {
    final errors = _fieldErrors[field];
    if (errors == null || errors.isEmpty) return null;
    return errors.first;
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    if (_saving) return;
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _error = l10n.translate('admin_session_title_required'));
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
      _fieldErrors = const {};
    });
    try {
      await widget.service.createAcademicSession(
        title: title,
        isCurrent: _isCurrent,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _fieldErrors = error is ApiException ? error.fieldErrors : const {};
        _error = _fieldErrors.isEmpty ? adminErrorText(error) : null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16.w,
        16.h,
        16.w,
        MediaQuery.of(context).viewInsets.bottom + 24.h,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.translate('admin_new_session'),
            style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 16.h),
          CustomTextField(
            label: l10n.translate('admin_session_title'),
            controller: _title,
            maxLength: 255,
          ),
          if (_serverError('title') != null) ...[
            SizedBox(height: 6.h),
            Text(
              _serverError('title')!,
              style: TextStyle(fontSize: 12.sp, color: AppColors.error),
            ),
          ],
          if (_serverError('is_current') != null) ...[
            SizedBox(height: 6.h),
            Text(
              _serverError('is_current')!,
              style: TextStyle(fontSize: 12.sp, color: AppColors.error),
            ),
          ],
          SizedBox(height: 12.h),
          Wrap(
            spacing: 8.w,
            children: [
              AppFilterChip(
                label: l10n.translate('admin_session_current'),
                selected: _isCurrent,
                onTap: () => setState(() => _isCurrent = !_isCurrent),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Text(
            l10n.translate('admin_session_current_hint'),
            style: TextStyle(fontSize: 12.sp),
          ),
          if (_error != null) ...[
            SizedBox(height: 8.h),
            Text(
              localizeAdminError(context, _error),
              style: TextStyle(fontSize: 13.sp, color: AppColors.error),
            ),
          ],
          SizedBox(height: 16.h),
          CustomButton(
            text: l10n.translate('save'),
            icon: Icons.check_rounded,
            isLoading: _saving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
