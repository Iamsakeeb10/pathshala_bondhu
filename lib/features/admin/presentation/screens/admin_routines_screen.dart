import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_filter_chip.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../core/network/api_exception.dart';
import '../../data/services/admin_v1_service.dart';
import '../../models/admin_daily_work.dart';
import '../../models/admin_form_models.dart';
import '../../models/admin_session.dart';
import '../../models/admin_v1_models.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_error_utils.dart';
import '../../utils/admin_v1_access.dart';
import '../widgets/admin_daily_widgets.dart';
import '../widgets/admin_form_widgets.dart';
import '../widgets/admin_list_ui.dart';

class AdminRoutinesScreen extends StatefulWidget {
  final AdminSession session;
  final AdminV1Service? service;
  final String initialTab;

  const AdminRoutinesScreen({
    super.key,
    required this.session,
    this.service,
    this.initialTab = 'class',
  });

  @override
  State<AdminRoutinesScreen> createState() => _AdminRoutinesScreenState();
}

class _AdminRoutinesScreenState extends State<AdminRoutinesScreen> {
  late final AdminV1Service _service;
  late String _tab;

  List<AdminOption> _classes = const [];
  String? _classId;
  bool _classesLoaded = false;

  bool _classLoading = true;
  bool _classForbidden = false;
  String? _classError;
  List<AdminRoutinePeriod> _classRoutines = const [];

  bool _examLoading = false;
  bool _examLoaded = false;
  bool _examForbidden = false;
  String? _examError;
  List<AdminRoutinePeriod> _examRoutines = const [];
  List<AdminOption> _examSessions = const [];
  List<AdminOption> _examFilters = const [];
  String? _examSessionId;
  String? _examFilterId;
  int _examLoadGeneration = 0;

  bool _diaryLoading = false;
  bool _diaryLoaded = false;
  bool _diaryForbidden = false;
  String? _diaryError;
  List<AdminDiaryEntry> _diaries = const [];
  int _diaryPage = 1;
  bool _diaryHasMore = false;
  bool _diaryMoreLoading = false;

  AdminAccessPolicy get _policy => AdminAccessPolicy(widget.session);
  bool _canClass(AdminAction action) =>
      canViewAdminClassRoutines(_policy, action);
  bool _canExam(AdminAction action) =>
      canViewAdminExamRoutines(_policy, action);
  bool _canDiary(AdminAction action) => canViewAdminDiary(_policy, action);

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AdminV1Service();
    final wanted = widget.initialTab == 'diary' || widget.initialTab == 'exam'
        ? widget.initialTab
        : 'class';
    if (wanted == 'diary' && _canDiary(AdminAction.view)) {
      _tab = 'diary';
    } else if (wanted == 'exam' && _canExam(AdminAction.view)) {
      _tab = 'exam';
    } else if (_canClass(AdminAction.view)) {
      _tab = 'class';
    } else if (_canExam(AdminAction.view)) {
      _tab = 'exam';
    } else if (_canDiary(AdminAction.view)) {
      _tab = 'diary';
    } else {
      _tab = 'class';
    }
    _loadTab();
  }

  Future<void> _ensureClasses({bool force = false}) async {
    if (_classesLoaded && !force) return;
    _classesLoaded = true;
    try {
      final classes = await _service.getClassBatches();
      if (!mounted) return;
      final options = classes
          .map(
            (item) => AdminOption(
              id: item.id,
              label: item.name.isEmpty ? item.id : item.name,
            ),
          )
          .toList(growable: false);
      if (options.isNotEmpty) {
        _classes = options;
        _classId ??= options.first.id;
        setState(() {});
      }
    } catch (_) {
      // Screens can still load without the class list.
    }
  }

  void _mergeClassesFromRoutines(List<AdminRoutinePeriod> routines) {
    final merged = <String, AdminOption>{
      for (final option in _classes) option.id: option,
    };
    for (final period in routines) {
      final id = (period.classId ?? '').trim();
      final name = (period.className ?? '').trim();
      if (id.isEmpty || merged.containsKey(id)) continue;
      merged[id] = AdminOption(id: id, label: name.isEmpty ? id : name);
    }
    if (merged.length != _classes.length) {
      _classes = merged.values.toList(growable: false);
    }
  }

  void _mergeClassesFromDiaries(List<AdminDiaryEntry> diaries) {
    final merged = <String, AdminOption>{
      for (final option in _classes) option.id: option,
    };
    for (final entry in diaries) {
      final id = (entry.classId ?? '').trim();
      final name = (entry.className ?? '').trim();
      if (id.isEmpty || merged.containsKey(id)) continue;
      merged[id] = AdminOption(id: id, label: name.isEmpty ? id : name);
    }
    if (merged.length != _classes.length) {
      _classes = merged.values.toList(growable: false);
    }
  }

  Future<void> _loadTab() async {
    switch (_tab) {
      case 'exam':
        await _loadExamRoutines();
        break;
      case 'diary':
        await _loadDiaries();
        break;
      default:
        await _loadClassRoutines();
        break;
    }
  }

  Future<void> _loadClassRoutines() async {
    if (!mounted) return;
    setState(() {
      _classLoading = true;
      _classError = null;
      _classForbidden = false;
    });
    try {
      await _ensureClasses();
      final routines = await _service.getClassRoutines(classId: _classId);
      if (!mounted) return;
      _mergeClassesFromRoutines(routines);
      setState(() {
        _classRoutines = routines;
        _classLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _classForbidden = isAdminApiForbidden(error);
        _classError = adminErrorText(error);
        _classLoading = false;
      });
    }
  }

  Future<void> _selectClass(String? classId) async {
    if (classId == null || classId == _classId) return;
    setState(() {
      _classId = classId;
      _classRoutines = const [];
      _examRoutines = const [];
      _diaries = const [];
      _examLoaded = false;
      _diaryLoaded = false;
      _diaryPage = 1;
    });
    await _loadTab();
  }

  Future<void> _loadExamRoutines() async {
    final generation = ++_examLoadGeneration;
    setState(() {
      _examLoading = true;
      _examError = null;
      _examForbidden = false;
    });
    try {
      await _ensureClasses();
      if (_examSessions.isEmpty) {
        try {
          final sessions = await _service.getAcademicSessionRecords();
          if (generation != _examLoadGeneration || !mounted) return;
          _examSessions = [
            for (final session in sessions)
              AdminOption(
                id: session.id,
                label: session.title.isEmpty ? session.id : session.title,
                raw: {'is_current': session.isCurrent},
              ),
          ];
          _examSessionId ??= _currentExamSessionId();
        } catch (_) {}
      }
      final index = await _service.getExamRoutineIndex(
        classId: _classId,
        academicSessionId: _examSessionId,
        examId: _examFilterId,
      );
      if (!mounted || generation != _examLoadGeneration) return;
      _mergeClassesFromRoutines(index.periods);
      setState(() {
        if (index.sessions.isNotEmpty) _examSessions = index.sessions;
        if (index.exams.isNotEmpty) _examFilters = index.exams;
        _examSessionId ??= index.academicSessionId ?? _currentExamSessionId();
        _examRoutines = index.periods;
        _examLoaded = true;
        _examLoading = false;
      });
    } catch (error) {
      if (!mounted || generation != _examLoadGeneration) return;
      setState(() {
        _examForbidden = isAdminApiForbidden(error);
        _examError = adminErrorText(error);
        _examLoaded = true;
        _examLoading = false;
      });
    }
  }

  String? _currentExamSessionId() {
    for (final session in _examSessions) {
      final current = session.raw['is_current'] ?? session.raw['isCurrent'];
      if (current == true || current == 1 || current == '1') {
        return session.id;
      }
    }
    return _examSessions.isEmpty ? null : _examSessions.first.id;
  }

  Future<void> _loadDiaries({bool more = false}) async {
    if (_diaryMoreLoading) return;
    final nextPage = more ? _diaryPage + 1 : 1;
    setState(() {
      if (more) {
        _diaryMoreLoading = true;
      } else {
        _diaryLoading = true;
        _diaryError = null;
        _diaryForbidden = false;
      }
    });
    try {
      await _ensureClasses();
      final page = await _service.getDiaries(classId: _classId, page: nextPage);
      if (!mounted) return;
      _mergeClassesFromDiaries(page.items);
      setState(() {
        _diaries = more ? [..._diaries, ...page.items] : page.items;
        _diaryPage = page.page;
        _diaryHasMore = page.hasMore;
        _diaryLoaded = true;
        _diaryLoading = false;
        _diaryMoreLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _diaryForbidden = isAdminApiForbidden(error);
        _diaryError = adminErrorText(error);
        _diaryLoaded = true;
        _diaryLoading = false;
        _diaryMoreLoading = false;
      });
    }
  }

  List<AdminRoutinePeriod> _visibleRoutines(List<AdminRoutinePeriod> routines) {
    final selected = _classId;
    if (selected == null || selected.isEmpty) return routines;
    final hasClassIds = routines.any(
      (item) => (item.classId ?? '').trim().isNotEmpty,
    );
    if (!hasClassIds) return routines;
    return routines
        .where(
          (item) => (item.classId ?? '').isEmpty || item.classId == selected,
        )
        .toList(growable: false);
  }

  List<AdminDiaryEntry> _visibleDiaries() {
    final selected = _classId;
    if (selected == null || selected.isEmpty) return _diaries;
    final hasClassIds = _diaries.any(
      (item) => (item.classId ?? '').trim().isNotEmpty,
    );
    if (!hasClassIds) return _diaries;
    return _diaries
        .where(
          (item) => (item.classId ?? '').isEmpty || item.classId == selected,
        )
        .toList(growable: false);
  }

  Future<void> _selectTab(String tab) async {
    if (_tab == tab) return;
    setState(() => _tab = tab);
    if (tab == 'class' && _classRoutines.isEmpty) {
      await _loadClassRoutines();
    } else if (tab == 'exam' && !_examLoaded) {
      await _loadExamRoutines();
    } else if (tab == 'diary' && !_diaryLoaded) {
      await _loadDiaries();
    }
  }

  Future<void> _openFilters(
    AppLocalizations l10n, {
    required bool showClass,
    required bool showExam,
    required bool showDiary,
  }) async {
    final tabs = <String>[
      if (showClass) 'class',
      if (showExam) 'exam',
      if (showDiary) 'diary',
    ];
    if (tabs.length <= 1) return;
    final selected = await showAdminFilterSheet<String>(
      context: context,
      builder: (_) => _AdminRoutineFilterSheet(
        tabs: tabs,
        initialTab: _tab,
        labels: {
          'class': l10n.translate('admin_class_routine'),
          'exam': l10n.translate('admin_exam_routine'),
          'diary': l10n.translate('admin_class_diary'),
        },
      ),
    );
    if (selected == null || !mounted) return;
    await _selectTab(selected);
  }

  Future<void> _openRoutineForm([AdminRoutinePeriod? period]) async {
    final saved = await guardAdminBottomSheet(
      () => showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        builder: (_) => AdminAsyncSheet<AdminRoutineOptions>(
          load: () => period == null
              ? _service.getClassRoutineCreateOptions()
              : _service.getClassRoutineEditOptions(period.id),
          closeOnError: true,
          onError: (error) {
            if (!mounted) return;
            showAdminSnack(
              context,
              localizeAdminError(context, adminErrorText(error)),
            );
          },
          builder: (_, options) => _RoutineFormSheet(
            service: _service,
            isEdit: period != null,
            options: options,
            period: period,
            fallbackClasses: _classes,
          ),
        ),
      ),
    );
    if (saved != true || !mounted) return;
    final l10n = AppLocalizations.of(context)!;
    showAdminSnack(
      context,
      l10n.translate(
        period == null ? 'admin_routine_created' : 'admin_routine_updated',
      ),
    );
    await _loadClassRoutines();
  }

  Future<void> _openExamRoutineForm([AdminRoutinePeriod? period]) async {
    final l10n = AppLocalizations.of(context)!;
    final saved = await guardAdminBottomSheet(
      () => showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        builder: (_) => AdminAsyncSheet<AdminRoutineOptions>(
          load: () => period == null
              ? _service.getExamRoutineCreateOptions()
              : _service.getExamRoutineEditOptions(period.id),
          closeOnError: true,
          onError: (error) {
            if (!mounted) return;
            showAdminSnack(
              context,
              localizeAdminError(context, adminErrorText(error)),
            );
          },
          builder: (_, options) => _ExamRoutineFormSheet(
            service: _service,
            isEdit: period != null,
            options: options,
            period: period,
            fallbackClasses: _classes,
            selectedClassId: _classId,
          ),
        ),
      ),
    );
    if (!mounted) return;
    if (saved == true) {
      showAdminSnack(
        context,
        l10n.translate(
          period == null
              ? 'admin_exam_routine_saved'
              : 'admin_exam_routine_updated',
        ),
      );
    }
    await _loadExamRoutines();
  }

  Future<void> _openDiary(AdminDiaryEntry entry) async {
    final l10n = AppLocalizations.of(context)!;
    await guardAdminBottomSheet(
      () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => AdminAsyncSheet<AdminDiaryEntry>(
          initialData: entry,
          load: () => _service.getDiary(entry.id),
          builder: (sheetContext, detail) =>
              _diaryDetail(sheetContext, l10n, detail),
        ),
      ),
    );
  }

  Widget _diaryDetail(
    BuildContext sheetContext,
    AppLocalizations l10n,
    AdminDiaryEntry detail,
  ) {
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
            detail.title.isEmpty
                ? l10n.translate('admin_class_diary')
                : detail.title,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.inkOf(sheetContext),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            [
              if ((detail.className ?? '').trim().isNotEmpty)
                detail.className!.trim(),
              if ((detail.subjectName ?? '').trim().isNotEmpty)
                detail.subjectName!.trim(),
              if ((detail.diaryDate ?? '').trim().isNotEmpty)
                adminDateDisplay(detail.diaryDate),
            ].join(' · '),
            style: TextStyle(
              fontSize: 12.sp,
              color: AppColors.mutedOf(sheetContext),
            ),
          ),
          if ((detail.description ?? '').trim().isNotEmpty) ...[
            SizedBox(height: 12.h),
            Text(
              detail.description!.trim(),
              style: TextStyle(
                fontSize: 13.sp,
                color: AppColors.inkOf(sheetContext),
              ),
            ),
          ],
          if ((detail.attachmentUrl ?? '').trim().isNotEmpty) ...[
            SizedBox(height: 12.h),
            SelectableText(
              detail.attachmentUrl!,
              style: TextStyle(fontSize: 12.sp, color: AppColors.primary),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canCreate = _canClass(AdminAction.create);
    final canEdit = _canClass(AdminAction.edit);
    final showClass = _canClass(AdminAction.view);
    final showExam = _canExam(AdminAction.view);
    final showDiary = _canDiary(AdminAction.view);
    final tabsCount = [showClass, showExam, showDiary].where((v) => v).length;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      floatingActionButton: _tab == 'class' && canCreate
          ? AdminCircularFab(
              key: const ValueKey('admin_routines_add_button'),
              tooltip: l10n.translate('admin_new_period'),
              onPressed: () => _openRoutineForm(),
            )
          : _tab == 'exam' && _canExam(AdminAction.create)
          ? AdminCircularFab(
              key: const ValueKey('admin_exam_routines_add_button'),
              tooltip: l10n.translate('admin_new_exam_routine'),
              onPressed: () => _openExamRoutineForm(),
            )
          : null,
      body: Column(
        children: [
          CustomAppBar(
            title: l10n.translate('admin_routines_diary'),
            actions: [
              if (tabsCount > 1)
                AdminFilterButton(
                  key: const ValueKey('admin_routines_filter_button'),
                  tooltip: l10n.translate('admin_filters'),
                  active: _tab != 'class',
                  onTap: () => _openFilters(
                    l10n,
                    showClass: showClass,
                    showExam: showExam,
                    showDiary: showDiary,
                  ),
                ),
            ],
          ),
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (_tab == 'diary' &&
                    notification.metrics.extentAfter < 200 &&
                    _diaryHasMore &&
                    !_diaryMoreLoading) {
                  _loadDiaries(more: true);
                }
                return false;
              },
              child: AppRefreshable(
                onRefresh: _loadTab,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 96.h),
                  children: [
                    if (_tab == 'class' && showClass)
                      _classRoutineSection(l10n, canEdit)
                    else if (_tab == 'exam' && showExam)
                      _examRoutineSection(l10n)
                    else if (_tab == 'diary' && showDiary)
                      _diarySection(l10n)
                    else
                      const AdminForbiddenState(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _classSelector() {
    if (_classes.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: DropdownButtonFormField<String>(
        value: _classes.any((item) => item.id == _classId) ? _classId : null,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: AppLocalizations.of(
            context,
          )!.translate('admin_class_batch'),
        ),
        items: [
          for (final option in _classes)
            DropdownMenuItem(
              value: option.id,
              child: Text(
                option.label.isEmpty ? option.id : option.label,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        onChanged: _selectClass,
      ),
    );
  }

  Widget _classRoutineSection(AppLocalizations l10n, bool canEdit) {
    final routines = _visibleRoutines(_classRoutines);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _classSelector(),
        AdminAsyncBody(
          loading: _classLoading,
          hasData: routines.isNotEmpty,
          forbidden: _classForbidden,
          error: _classError,
          empty: routines.isEmpty,
          emptyMessage: l10n.translate('admin_no_routines'),
          emptyIcon: Icons.calendar_view_week_outlined,
          onRetry: _loadClassRoutines,
          child: Column(
            children: [
              if (_classError != null)
                Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: AdminInlineBanner(
                    message: localizeAdminError(context, _classError),
                    onRetry: _loadClassRoutines,
                  ),
                ),
              _routinesList(
                routines,
                onTap: canEdit ? (period) => _openRoutineForm(period) : null,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _examRoutineSection(AppLocalizations l10n) {
    final routines = _visibleRoutines(_examRoutines);
    final canEdit = _canExam(AdminAction.edit);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _classSelector(),
        if (_examSessions.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: DropdownButtonFormField<String>(
              value: _examSessions.any((item) => item.id == _examSessionId)
                  ? _examSessionId
                  : null,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.translate('academic_session'),
              ),
              items: [
                for (final option in _examSessions)
                  DropdownMenuItem(
                    value: option.id,
                    child: Text(
                      option.label.isEmpty ? option.id : option.label,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (value) {
                if (value == null || value == _examSessionId) return;
                setState(() => _examSessionId = value);
                _loadExamRoutines();
              },
            ),
          ),
        if (_examFilters.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: DropdownButtonFormField<String>(
              value: _examFilters.any((item) => item.id == _examFilterId)
                  ? _examFilterId
                  : '',
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.translate('admin_exam_routine'),
              ),
              items: [
                DropdownMenuItem(
                  value: '',
                  child: Text(l10n.translate('admin_exam_routine')),
                ),
                for (final option in _examFilters)
                  DropdownMenuItem(
                    value: option.id,
                    child: Text(
                      option.label.isEmpty ? option.id : option.label,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (value) {
                final next = (value ?? '').trim();
                setState(() => _examFilterId = next.isEmpty ? null : next);
                _loadExamRoutines();
              },
            ),
          ),
        AdminAsyncBody(
          loading: _examLoading || !_examLoaded,
          hasData: routines.isNotEmpty,
          forbidden: _examForbidden,
          error: _examError,
          empty: routines.isEmpty,
          emptyMessage: l10n.translate('admin_no_routines'),
          emptyIcon: Icons.event_note_outlined,
          onRetry: _loadExamRoutines,
          child: Column(
            children: [
              if (_examError != null)
                Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: AdminInlineBanner(
                    message: localizeAdminError(context, _examError),
                    onRetry: _loadExamRoutines,
                  ),
                ),
              _routinesList(
                routines,
                onTap: canEdit
                    ? (period) => _openExamRoutineForm(period)
                    : null,
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _dayLabel(AppLocalizations l10n, String? day) {
    final raw = (day ?? '').trim();
    switch (raw.toLowerCase()) {
      case 'sunday':
        return l10n.translate('sunday');
      case 'monday':
        return l10n.translate('monday');
      case 'tuesday':
        return l10n.translate('tuesday');
      case 'wednesday':
        return l10n.translate('wednesday');
      case 'thursday':
        return l10n.translate('thursday');
      case 'friday':
        return l10n.translate('friday');
      case 'saturday':
        return l10n.translate('saturday');
      default:
        return raw;
    }
  }

  Widget _routinesList(
    List<AdminRoutinePeriod> routines, {
    void Function(AdminRoutinePeriod)? onTap,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return AppGroupedCard(
      children: [
        for (final period in routines)
          AppListRow(
            icon: Icons.schedule_outlined,
            title:
                [
                  if ((period.subjectName ?? '').trim().isNotEmpty)
                    period.subjectName!.trim(),
                  if ((period.className ?? '').trim().isNotEmpty)
                    period.className!.trim(),
                ].join(' · ').trim().isEmpty
                ? l10n.translate('not_available')
                : [
                    if ((period.subjectName ?? '').trim().isNotEmpty)
                      period.subjectName!.trim(),
                    if ((period.className ?? '').trim().isNotEmpty)
                      period.className!.trim(),
                  ].join(' · '),
            subtitle: [
              if ((period.day ?? '').trim().isNotEmpty)
                _dayLabel(l10n, period.day),
              [
                adminTimeDisplay(period.startTime),
                adminTimeDisplay(period.endTime),
              ].where((time) => time.isNotEmpty).join(' – '),
              if ((period.teacherName ?? '').trim().isNotEmpty)
                period.teacherName!.trim(),
              if ((period.roomNumber ?? '').trim().isNotEmpty)
                '${l10n.translate('admin_room')} ${period.roomNumber!.trim()}',
            ].where((part) => part.isNotEmpty).join(' · '),
            onTap: onTap == null ? null : () => onTap(period),
            trailing: onTap == null ? const SizedBox.shrink() : null,
          ),
      ],
    );
  }

  Widget _diarySection(AppLocalizations l10n) {
    final diaries = _visibleDiaries();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _classSelector(),
        AdminAsyncBody(
          loading: _diaryLoading || !_diaryLoaded,
          hasData: diaries.isNotEmpty,
          forbidden: _diaryForbidden,
          error: _diaryError,
          empty: diaries.isEmpty,
          emptyMessage: l10n.translate('admin_no_diary_entries'),
          emptyIcon: Icons.menu_book_outlined,
          onRetry: _loadDiaries,
          child: Column(
            children: [
              if (_diaryError != null)
                Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: AdminInlineBanner(
                    message: localizeAdminError(context, _diaryError),
                    onRetry: _loadDiaries,
                  ),
                ),
              AppGroupedCard(
                children: [
                  for (final entry in diaries)
                    AppListRow(
                      icon: Icons.menu_book_outlined,
                      title: entry.title.isEmpty
                          ? l10n.translate('admin_class_diary')
                          : entry.title,
                      subtitle: [
                        if ((entry.className ?? '').trim().isNotEmpty)
                          entry.className!.trim(),
                        if ((entry.subjectName ?? '').trim().isNotEmpty)
                          entry.subjectName!.trim(),
                        if ((entry.diaryDate ?? '').trim().isNotEmpty)
                          adminDateDisplay(entry.diaryDate),
                      ].join(' · '),
                      onTap: () => _openDiary(entry),
                    ),
                ],
              ),
              AdminLoadMoreFooter(
                loading: _diaryMoreLoading,
                error: null,
                hasMore: _diaryHasMore,
                onLoadMore: () => _loadDiaries(more: true),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RoutineFormSheet extends StatefulWidget {
  final AdminV1Service service;
  final bool isEdit;
  final AdminRoutineOptions options;
  final AdminRoutinePeriod? period;
  final List<AdminOption> fallbackClasses;

  const _RoutineFormSheet({
    required this.service,
    required this.isEdit,
    required this.options,
    this.period,
    this.fallbackClasses = const [],
  });

  @override
  State<_RoutineFormSheet> createState() => _RoutineFormSheetState();
}

class _RoutineFormSheetState extends State<_RoutineFormSheet> {
  static const _days = [
    'Saturday',
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
  ];

  late final TextEditingController _start;
  late final TextEditingController _end;
  late final TextEditingController _room;
  String? _classId;
  String? _subjectId;
  String? _teacherId;
  String? _day;
  Set<String> _daysSelected = {};
  bool _saving = false;
  String? _error;

  Map<String, dynamic> get _current => widget.options.current;

  @override
  void initState() {
    super.initState();
    final current = _current;
    final period = widget.period;
    _start = TextEditingController(
      text: adminTimeDisplay(
        _str(current['start_time']) ?? period?.startTime ?? '',
      ),
    );
    _end = TextEditingController(
      text: adminTimeDisplay(
        _str(current['end_time']) ?? period?.endTime ?? '',
      ),
    );
    _room = TextEditingController(
      text:
          _str(current['room_number']) ??
          _str(current['room']) ??
          period?.roomNumber ??
          '',
    );
    _classId = _match(
      widget.options.classes,
      _str(current['class_id']) ?? period?.classId,
    );
    _subjectId = _match(
      widget.options.subjects,
      _str(current['subject_id']) ?? period?.subjectId,
    );
    _teacherId = _match(
      widget.options.teachers,
      _str(current['teacher_id']) ?? period?.teacherId,
    );
    final dayRaw = current['day'] ?? period?.day;
    if (dayRaw is List) {
      _daysSelected = dayRaw.map((item) => item.toString()).toSet();
    } else if (dayRaw != null) {
      _day = _matchDay(dayRaw.toString());
      _daysSelected = {if (_day != null) _day!};
    }
  }

  static String? _str(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  Future<void> _pickTime(TextEditingController controller) async {
    final current = adminTimeTo24Hour(controller.text);
    final parts = (current ?? '').split(':');
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: parts.length == 2 ? int.tryParse(parts[0]) ?? 9 : 9,
        minute: parts.length == 2 ? int.tryParse(parts[1]) ?? 0 : 0,
      ),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
          child: child!,
        );
      },
    );
    if (picked == null || !mounted) return;
    final value =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    setState(() => controller.text = adminTimeDisplay(value));
  }

  static String? _match(List<AdminOption> options, String? value) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) return null;
    for (final option in options) {
      if (option.id == raw || option.label == raw) return option.id;
    }
    return null;
  }

  String? _matchDay(String value) {
    final lower = value.trim().toLowerCase();
    for (final day in _days) {
      if (day.toLowerCase() == lower) return day;
    }
    return null;
  }

  @override
  void dispose() {
    _start.dispose();
    _end.dispose();
    _room.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    if (_classId == null || _subjectId == null || _teacherId == null) {
      setState(() => _error = l10n.translate('admin_fill_required_fields'));
      return;
    }
    final start = _start.text.trim();
    final end = _end.text.trim();
    if (start.isEmpty || end.isEmpty) {
      setState(() => _error = l10n.translate('admin_fill_required_fields'));
      return;
    }
    if (_daysSelected.isEmpty) {
      setState(() => _error = l10n.translate('admin_select_day'));
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final fields = <String, dynamic>{
      'class_id': _idValue(_classId!),
      'subject_id': _idValue(_subjectId!),
      'teacher_id': _idValue(_teacherId!),
      'start_time': adminTimeTo24Hour(start) ?? start,
      'end_time': adminTimeTo24Hour(end) ?? end,
      if (_room.text.trim().isNotEmpty) 'room_number': _room.text.trim(),
      if (widget.isEdit)
        'day': _day ?? _daysSelected.first
      else
        'day': _daysSelected.toList(growable: false),
    };
    try {
      if (widget.isEdit && widget.period != null) {
        await widget.service.updateClassRoutine(widget.period!.id, fields);
      } else {
        await widget.service.createClassRoutine(fields);
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = adminErrorText(error);
      });
    }
  }

  static String _localizedDay(AppLocalizations l10n, String day) {
    switch (day.toLowerCase()) {
      case 'sunday':
        return l10n.translate('sunday');
      case 'monday':
        return l10n.translate('monday');
      case 'tuesday':
        return l10n.translate('tuesday');
      case 'wednesday':
        return l10n.translate('wednesday');
      case 'thursday':
        return l10n.translate('thursday');
      case 'friday':
        return l10n.translate('friday');
      case 'saturday':
        return l10n.translate('saturday');
      default:
        return day;
    }
  }

  static Object _idValue(String id) => int.tryParse(id) ?? id;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final classes = widget.options.classes.isNotEmpty
        ? widget.options.classes
        : widget.fallbackClasses;
    final viewInsets = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, viewInsets + 24.h),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.translate(
                widget.isEdit ? 'admin_edit_period' : 'admin_new_period',
              ),
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.inkOf(context),
              ),
            ),
            SizedBox(height: 16.h),
            if (_error != null)
              Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: AdminInlineBanner(
                  message: localizeAdminError(context, _error),
                ),
              ),
            if (classes.isNotEmpty)
              DropdownButtonFormField<String>(
                value: _classId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.translate('admin_class_batch'),
                ),
                items: [
                  for (final option in classes)
                    DropdownMenuItem(
                      value: option.id,
                      child: Text(
                        option.label.isEmpty ? option.id : option.label,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) => setState(() => _classId = value),
              ),
            SizedBox(height: 12.h),
            if (widget.options.subjects.isEmpty)
              Text(l10n.translate('admin_no_subjects_for_routine'))
            else
              DropdownButtonFormField<String>(
                value: _subjectId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.translate('admin_subject'),
                ),
                items: [
                  for (final option in widget.options.subjects)
                    DropdownMenuItem(
                      value: option.id,
                      child: Text(
                        option.label.isEmpty ? option.id : option.label,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) => setState(() => _subjectId = value),
              ),
            if (widget.options.teachers.isNotEmpty) ...[
              SizedBox(height: 12.h),
              DropdownButtonFormField<String>(
                value: _teacherId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.translate('admin_teacher'),
                ),
                items: [
                  for (final option in widget.options.teachers)
                    DropdownMenuItem(
                      value: option.id,
                      child: Text(
                        option.label.isEmpty ? option.id : option.label,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) => setState(() => _teacherId = value),
              ),
            ],
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _start,
                    readOnly: true,
                    onTap: () => _pickTime(_start),
                    decoration: InputDecoration(
                      labelText: l10n.translate('admin_start_time'),
                      hintText: '9:00 AM',
                      suffixIcon: const Icon(Icons.access_time),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: TextField(
                    controller: _end,
                    readOnly: true,
                    onTap: () => _pickTime(_end),
                    decoration: InputDecoration(
                      labelText: l10n.translate('admin_end_time'),
                      hintText: '9:45 AM',
                      suffixIcon: const Icon(Icons.access_time),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: _room,
              decoration: InputDecoration(
                labelText: l10n.translate('admin_room_number'),
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              l10n.translate('admin_day'),
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.inkOf(context),
              ),
            ),
            SizedBox(height: 8.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                for (final day in _days)
                  AppFilterChip(
                    label: _localizedDay(l10n, day),
                    selected: _daysSelected.contains(day),
                    onTap: () {
                      setState(() {
                        if (widget.isEdit) {
                          _daysSelected = {day};
                          _day = day;
                        } else if (!_daysSelected.add(day)) {
                          _daysSelected.remove(day);
                        }
                      });
                    },
                  ),
              ],
            ),
            SizedBox(height: 20.h),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(l10n.translate('save')),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExamRoutineRow {
  String? subjectId;
  DateTime? date;
  final TextEditingController dateText;
  final TextEditingController start;
  final TextEditingController end;
  final TextEditingController room;

  _ExamRoutineRow({
    this.subjectId,
    this.date,
    String start = '',
    String end = '',
    String room = '',
  }) : dateText = TextEditingController(
         text: date == null ? '' : adminDateDisplay(adminIsoDate(date)),
       ),
       start = TextEditingController(text: start),
       end = TextEditingController(text: end),
       room = TextEditingController(text: room);

  void dispose() {
    dateText.dispose();
    start.dispose();
    end.dispose();
    room.dispose();
  }
}

class _ExamRoutineFormSheet extends StatefulWidget {
  final AdminV1Service service;
  final bool isEdit;
  final AdminRoutineOptions options;
  final AdminRoutinePeriod? period;
  final List<AdminOption> fallbackClasses;
  final String? selectedClassId;

  const _ExamRoutineFormSheet({
    required this.service,
    required this.isEdit,
    required this.options,
    this.period,
    this.fallbackClasses = const [],
    this.selectedClassId,
  });

  @override
  State<_ExamRoutineFormSheet> createState() => _ExamRoutineFormSheetState();
}

class _ExamRoutineFormSheetState extends State<_ExamRoutineFormSheet> {
  String? _examId;
  String? _classId;
  bool _saving = false;
  String? _error;
  Map<String, List<String>> _fieldErrors = const {};
  late final List<_ExamRoutineRow> _rows;
  late List<AdminOption> _exams;
  late List<AdminOption> _allSubjects;
  List<AdminOption> _batchSubjects = const [];
  bool _batchSubjectsKnown = false;

  List<AdminOption> get _classes => widget.options.classes.isNotEmpty
      ? widget.options.classes
      : widget.fallbackClasses;

  List<AdminOption> get _subjects {
    final source = _batchSubjectsKnown ? _batchSubjects : _allSubjects;
    return _withCurrent(
      source,
      widget.period?.subjectId,
      widget.period?.subjectName,
    );
  }

  Map<String, dynamic> get _current => widget.options.current;

  List<AdminOption> _withCurrent(
    List<AdminOption> options,
    String? id,
    String? label,
  ) {
    final value = (id ?? '').trim();
    if (value.isEmpty || options.any((item) => item.id == value)) {
      return options;
    }
    return [
      ...options,
      AdminOption(
        id: value,
        label: (label ?? '').trim().isEmpty ? value : label!.trim(),
      ),
    ];
  }

  Future<void> _loadClassSubjects() async {
    final classId = _classId;
    if ((classId ?? '').isEmpty) return;
    var subjects = const <AdminOption>[];
    try {
      final record = await widget.service.getClassRecord(classId!);
      if (record != null) subjects = record.subjects;
    } catch (_) {}
    if (subjects.isEmpty ||
        subjects.every(
          (item) => item.label.trim().isEmpty || item.label.trim() == item.id,
        )) {
      try {
        final records = await widget.service.getSubjectRecords();
        final names = {
          for (final item in records)
            if (item.id.isNotEmpty)
              item.id: AdminOption(
                id: item.id,
                label: item.name.isEmpty ? item.id : item.name,
              ),
        };
        if (subjects.isEmpty) {
          subjects = names.values.toList(growable: false);
        } else {
          subjects = [for (final item in subjects) names[item.id] ?? item];
        }
      } catch (_) {
        if (subjects.isEmpty) subjects = _allSubjects;
      }
    }
    if (!mounted || _classId != classId) return;
    if (subjects.isEmpty) subjects = _allSubjects;
    setState(() {
      _batchSubjects = subjects;
      _batchSubjectsKnown = subjects.isNotEmpty;
      final allowed = {for (final item in _subjects) item.id};
      for (final row in _rows) {
        if ((row.subjectId ?? '').isNotEmpty &&
            !allowed.contains(row.subjectId)) {
          row.subjectId = null;
        }
      }
    });
  }

  @override
  void initState() {
    super.initState();
    final current = _current;
    final period = widget.period;
    _exams = _withCurrent(
      widget.options.exams,
      _str(current['exam_id']) ?? period?.examId,
      period?.examName,
    );
    _allSubjects = widget.options.subjects;
    _examId = _match(_exams, _str(current['exam_id']) ?? period?.examId);
    _classId = _match(
      _classes,
      _str(current['class_id']) ?? period?.classId ?? widget.selectedClassId,
    );
    if (widget.isEdit) {
      _rows = [
        _ExamRoutineRow(
          subjectId: _match(
            _subjects,
            _str(current['subject_id']) ?? period?.subjectId,
          ),
          date: DateTime.tryParse(_str(current['date']) ?? period?.day ?? ''),
          start: adminTimeDisplay(
            _str(current['start_time']) ?? period?.startTime ?? '',
          ),
          end: adminTimeDisplay(
            _str(current['end_time']) ?? period?.endTime ?? '',
          ),
          room:
              _str(current['room_number']) ??
              _str(current['room']) ??
              period?.roomNumber ??
              '',
        ),
      ];
    } else {
      _rows = [_ExamRoutineRow()];
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadClassSubjects());
  }

  @override
  void dispose() {
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }

  String? _serverError(String field) {
    final errors = _fieldErrors[field];
    if (errors == null || errors.isEmpty) return null;
    return errors.first;
  }

  static String? _str(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static String? _match(List<AdminOption> options, String? value) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) return null;
    for (final option in options) {
      if (option.id == raw || option.label == raw) return option.id;
    }
    return null;
  }

  static Object _idValue(String id) => int.tryParse(id) ?? id;

  int? _minutes(String display) {
    final value = adminTimeTo24Hour(display);
    if (value == null) return null;
    final parts = value.split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return hour * 60 + minute;
  }

  Future<void> _pickDate(_ExamRoutineRow row) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: row.date ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );
    if (picked == null || !mounted) return;
    setState(() {
      row.date = picked;
      row.dateText.text = adminDateDisplay(adminIsoDate(picked));
    });
  }

  Future<void> _pickTime(TextEditingController controller) async {
    final current = adminTimeTo24Hour(controller.text);
    final parts = (current ?? '').split(':');
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: parts.length == 2 ? int.tryParse(parts[0]) ?? 9 : 9,
        minute: parts.length == 2 ? int.tryParse(parts[1]) ?? 0 : 0,
      ),
    );
    if (picked == null || !mounted) return;
    final value =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    setState(() => controller.text = adminTimeDisplay(value));
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    if (_saving) return;
    if (_exams.isEmpty) {
      setState(() => _error = l10n.translate('admin_no_exams_for_routine'));
      return;
    }
    if (_subjects.isEmpty) {
      setState(() => _error = l10n.translate('admin_no_subjects_for_routine'));
      return;
    }
    if (_examId == null || _classId == null) {
      setState(() => _error = l10n.translate('admin_fill_required_fields'));
      return;
    }
    for (final row in _rows) {
      if ((row.subjectId ?? '').isEmpty || row.date == null) {
        setState(() => _error = l10n.translate('admin_fill_required_fields'));
        return;
      }
      if (row.start.text.trim().isEmpty || row.end.text.trim().isEmpty) {
        setState(() => _error = l10n.translate('admin_exam_time_required'));
        return;
      }
      final start = _minutes(row.start.text);
      final end = _minutes(row.end.text);
      if (start == null || end == null || end <= start) {
        setState(() => _error = l10n.translate('admin_exam_end_after_start'));
        return;
      }
    }
    for (var i = 0; i < _rows.length; i++) {
      final left = _rows[i];
      final leftStart = _minutes(left.start.text);
      final leftEnd = _minutes(left.end.text);
      if (left.date == null || leftStart == null || leftEnd == null) continue;
      for (var j = i + 1; j < _rows.length; j++) {
        final right = _rows[j];
        if (right.date == null ||
            adminIsoDate(left.date!) != adminIsoDate(right.date!)) {
          continue;
        }
        final rightStart = _minutes(right.start.text);
        final rightEnd = _minutes(right.end.text);
        if (rightStart == null || rightEnd == null) continue;
        if (leftStart < rightEnd && rightStart < leftEnd) {
          setState(() => _error = l10n.translate('admin_exam_time_overlap'));
          return;
        }
      }
    }
    setState(() {
      _saving = true;
      _error = null;
      _fieldErrors = const {};
    });
    try {
      if (widget.isEdit && widget.period != null) {
        final row = _rows.first;
        await widget.service.updateExamRoutine(widget.period!.id, {
          'exam_id': _idValue(_examId!),
          'class_id': _idValue(_classId!),
          'subject_id': _idValue(row.subjectId!),
          'date': adminIsoDate(row.date!),
          'start_time': adminTimeTo24Hour(row.start.text) ?? row.start.text,
          'end_time': adminTimeTo24Hour(row.end.text) ?? row.end.text,
          if (row.room.text.trim().isNotEmpty)
            'room_number': row.room.text.trim(),
        });
      } else {
        await widget.service.createExamRoutine({
          'exam_id': _idValue(_examId!),
          'class_id': _idValue(_classId!),
          'routines': [
            for (final row in _rows)
              {
                'subject_id': _idValue(row.subjectId!),
                'date': adminIsoDate(row.date!),
                'start_time':
                    adminTimeTo24Hour(row.start.text) ?? row.start.text,
                'end_time': adminTimeTo24Hour(row.end.text) ?? row.end.text,
                if (row.room.text.trim().isNotEmpty)
                  'room_number': row.room.text.trim(),
              },
          ],
        });
      }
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
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.translate(
                widget.isEdit
                    ? 'admin_edit_exam_routine'
                    : 'admin_new_exam_routine',
              ),
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 16.h),
            if (_exams.isEmpty)
              Text(l10n.translate('admin_no_exams_for_routine'))
            else
              DropdownButtonFormField<String>(
                value: _exams.any((item) => item.id == _examId)
                    ? _examId
                    : null,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.translate('admin_exams_results'),
                ),
                items: [
                  for (final option in _exams)
                    DropdownMenuItem(
                      value: option.id,
                      child: Text(
                        option.label,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) => setState(() => _examId = value),
              ),
            if (_serverError('exam_id') != null) ...[
              SizedBox(height: 6.h),
              Text(
                _serverError('exam_id')!,
                style: TextStyle(color: AppColors.error, fontSize: 12.sp),
              ),
            ],
            SizedBox(height: 12.h),
            DropdownButtonFormField<String>(
              value: _classes.any((item) => item.id == _classId)
                  ? _classId
                  : null,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.translate('admin_class_batch'),
              ),
              items: [
                for (final option in _classes)
                  DropdownMenuItem(
                    value: option.id,
                    child: Text(option.label, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (value) {
                setState(() {
                  _classId = value;
                  _batchSubjectsKnown = false;
                });
                _loadClassSubjects();
              },
            ),
            if (_serverError('class_id') != null) ...[
              SizedBox(height: 6.h),
              Text(
                _serverError('class_id')!,
                style: TextStyle(color: AppColors.error, fontSize: 12.sp),
              ),
            ],
            if (_subjects.isEmpty) ...[
              SizedBox(height: 12.h),
              Text(l10n.translate('admin_no_subjects_for_routine')),
            ],
            for (var i = 0; i < _rows.length; i++) ...[
              SizedBox(height: 16.h),
              DropdownButtonFormField<String>(
                value: _subjects.any((item) => item.id == _rows[i].subjectId)
                    ? _rows[i].subjectId
                    : null,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.translate('admin_subjects'),
                ),
                items: [
                  for (final option in _subjects)
                    DropdownMenuItem(
                      value: option.id,
                      child: Text(
                        option.label,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) =>
                    setState(() => _rows[i].subjectId = value),
              ),
              if (_serverError('subject_id') != null ||
                  _serverError('routines.$i.subject_id') != null) ...[
                SizedBox(height: 6.h),
                Text(
                  _serverError('routines.$i.subject_id') ??
                      _serverError('subject_id')!,
                  style: TextStyle(color: AppColors.error, fontSize: 12.sp),
                ),
              ],
              SizedBox(height: 12.h),
              TextField(
                readOnly: true,
                controller: _rows[i].dateText,
                onTap: () => _pickDate(_rows[i]),
                decoration: InputDecoration(
                  labelText: l10n.translate('admin_exam_date_required'),
                  suffixIcon: const Icon(Icons.event_outlined),
                  errorText:
                      _serverError('routines.$i.date') ??
                      (i == 0 ? _serverError('date') : null),
                ),
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _rows[i].start,
                      readOnly: true,
                      onTap: () => _pickTime(_rows[i].start),
                      decoration: InputDecoration(
                        labelText: l10n.translate('admin_start_time'),
                        errorText:
                            _serverError('routines.$i.start_time') ??
                            (i == 0 ? _serverError('start_time') : null),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: TextField(
                      controller: _rows[i].end,
                      readOnly: true,
                      onTap: () => _pickTime(_rows[i].end),
                      decoration: InputDecoration(
                        labelText: l10n.translate('admin_end_time'),
                        errorText:
                            _serverError('routines.$i.end_time') ??
                            (i == 0 ? _serverError('end_time') : null),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: _rows[i].room,
                decoration: InputDecoration(
                  labelText: l10n.translate('admin_room'),
                  errorText:
                      _serverError('routines.$i.room_number') ??
                      (i == 0 ? _serverError('room_number') : null),
                ),
              ),
            ],
            if (!widget.isEdit) ...[
              SizedBox(height: 8.h),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => setState(() => _rows.add(_ExamRoutineRow())),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.translate('admin_add_exam_row')),
                ),
              ),
            ],
            if (_error != null) ...[
              SizedBox(height: 8.h),
              Text(
                localizeAdminError(context, _error),
                style: TextStyle(color: AppColors.error, fontSize: 13.sp),
              ),
            ] else if (_fieldErrors.isNotEmpty) ...[
              SizedBox(height: 8.h),
              Text(
                localizeAdminError(
                  context,
                  _fieldErrors.values
                      .expand((items) => items)
                      .firstWhere(
                        (item) => item.trim().isNotEmpty,
                        orElse: () => '',
                      ),
                ),
                style: TextStyle(color: AppColors.error, fontSize: 13.sp),
              ),
            ],
            SizedBox(height: 16.h),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(l10n.translate('save')),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminRoutineFilterSheet extends StatefulWidget {
  final List<String> tabs;
  final String initialTab;
  final Map<String, String> labels;

  const _AdminRoutineFilterSheet({
    required this.tabs,
    required this.initialTab,
    required this.labels,
  });

  @override
  State<_AdminRoutineFilterSheet> createState() =>
      _AdminRoutineFilterSheetState();
}

class _AdminRoutineFilterSheetState extends State<_AdminRoutineFilterSheet> {
  late String _tab;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AdminFilterSheetFrame(
      title: l10n.translate('admin_filters'),
      onApply: () => Navigator.of(context).pop(_tab),
      children: [
        AdminFilterSectionLabel(l10n.translate('admin_filter_section')),
        SizedBox(height: 8.h),
        AdminFilterChipWrap(
          children: [
            for (final tab in widget.tabs)
              AdminFilterChipOption(
                key: ValueKey('admin_routines_filter_$tab'),
                label: widget.labels[tab] ?? tab,
                selected: _tab == tab,
                onTap: () => setState(() => _tab = tab),
              ),
          ],
        ),
      ],
    );
  }
}
