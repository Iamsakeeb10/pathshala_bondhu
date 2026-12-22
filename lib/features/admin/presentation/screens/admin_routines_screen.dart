import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_filter_chip.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/custom_appbar.dart';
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
    if (_examLoading) return;
    setState(() {
      _examLoading = true;
      _examError = null;
      _examForbidden = false;
    });
    try {
      await _ensureClasses();
      final routines = await _service.getExamRoutines(classId: _classId);
      if (!mounted) return;
      _mergeClassesFromRoutines(routines);
      setState(() {
        _examRoutines = routines;
        _examLoaded = true;
        _examLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _examForbidden = isAdminApiForbidden(error);
        _examError = adminErrorText(error);
        _examLoaded = true;
        _examLoading = false;
      });
    }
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _classSelector(),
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
              _routinesList(routines),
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
            if (widget.options.subjects.isNotEmpty) ...[
              SizedBox(height: 12.h),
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
            ],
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
