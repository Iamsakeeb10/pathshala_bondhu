import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_filter_chip.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../data/services/admin_v1_service.dart';
import '../../models/admin_form_models.dart';
import '../../models/admin_session.dart';
import '../../models/admin_v1_models.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_error_utils.dart';
import '../../utils/admin_v1_access.dart';
import '../widgets/admin_daily_widgets.dart';
import '../widgets/admin_form_widgets.dart';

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
  bool _can(AdminAction action) => canViewAdminRoutines(_policy, action);

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab == 'diary' || widget.initialTab == 'exam'
        ? widget.initialTab
        : 'class';
    _service = widget.service ?? AdminV1Service();
    _loadClassRoutines();
  }

  Future<void> _loadClassRoutines() async {
    if (!mounted) return;
    setState(() {
      _classLoading = true;
      _classError = null;
      _classForbidden = false;
    });
    try {
      final classes = _classes.isEmpty
          ? await _service.getClassBatches()
          : const <AdminClassBatch>[];
      final options = _classes.isNotEmpty
          ? _classes
          : classes
                .map(
                  (item) => AdminOption(
                    id: item.id,
                    label: item.name.isEmpty ? item.id : item.name,
                  ),
                )
                .toList(growable: false);
      final selected =
          _classId ?? (options.isNotEmpty ? options.first.id : null);
      final routines = selected == null
          ? const <AdminRoutinePeriod>[]
          : await _service.getClassRoutines(classId: selected);
      if (!mounted) return;
      setState(() {
        _classes = options;
        _classId = selected;
        _classRoutines = routines;
        _classLoading = false;
      });
      if (_tab == 'diary' && !_diaryLoaded) await _loadDiaries();
      if (_tab == 'exam' && !_examLoaded) await _loadExamRoutines();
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
      _classLoading = true;
      _classError = null;
      _classRoutines = const [];
      _diaryLoaded = false;
      _diaries = const [];
      _examLoaded = false;
      _examRoutines = const [];
    });
    try {
      final routines = await _service.getClassRoutines(classId: classId);
      if (!mounted) return;
      setState(() {
        _classRoutines = routines;
        _classLoading = false;
      });
      if (_tab == 'diary') await _loadDiaries();
      if (_tab == 'exam') await _loadExamRoutines();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _classForbidden = isAdminApiForbidden(error);
        _classError = adminErrorText(error);
        _classLoading = false;
      });
    }
  }

  Future<void> _loadExamRoutines() async {
    if (_examLoading) return;
    setState(() {
      _examLoading = true;
      _examError = null;
      _examForbidden = false;
    });
    try {
      final routines = await _service.getExamRoutines(classId: _classId);
      if (!mounted) return;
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
      final page = await _service.getDiaries(classId: _classId, page: nextPage);
      if (!mounted) return;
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

  Future<void> _openRoutineForm([AdminRoutinePeriod? period]) async {
    AdminRoutineOptions options;
    try {
      options = period == null
          ? await _service.getClassRoutineCreateOptions()
          : await _service.getClassRoutineEditOptions(period.id);
    } catch (error) {
      if (!mounted) return;
      showAdminSnack(
        context,
        localizeAdminError(context, adminErrorText(error)),
      );
      return;
    }
    if (!mounted) return;
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _RoutineFormSheet(
        service: _service,
        isEdit: period != null,
        options: options,
        period: period,
        fallbackClasses: _classes,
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
    AdminDiaryEntry detail = entry;
    try {
      detail = await _service.getDiary(entry.id);
    } catch (_) {}
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canCreate = _can(AdminAction.create);
    final canEdit = _can(AdminAction.edit);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(
            title: l10n.translate('admin_routines_diary'),
            actions: [
              if (_tab == 'class' && canCreate)
                IconButton(
                  tooltip: l10n.translate('admin_new_period'),
                  onPressed: _classes.isEmpty ? null : () => _openRoutineForm(),
                  icon: const Icon(Icons.add_rounded),
                ),
            ],
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 32.h),
              children: [
                AppFilterChipRow(
                  children: [
                    AppFilterChip(
                      label: l10n.translate('admin_class_routine'),
                      selected: _tab == 'class',
                      onTap: () => setState(() => _tab = 'class'),
                    ),
                    AppFilterChip(
                      label: l10n.translate('admin_exam_routine'),
                      selected: _tab == 'exam',
                      onTap: () {
                        setState(() => _tab = 'exam');
                        if (!_examLoaded) _loadExamRoutines();
                      },
                    ),
                    AppFilterChip(
                      label: l10n.translate('admin_class_diary'),
                      selected: _tab == 'diary',
                      onTap: () {
                        setState(() => _tab = 'diary');
                        if (!_diaryLoaded) _loadDiaries();
                      },
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                if (_tab == 'class') _classRoutineSection(l10n, canEdit),
                if (_tab == 'exam') _examRoutineSection(l10n),
                if (_tab == 'diary') _diarySection(l10n),
              ],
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
        value: _classId,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _classSelector(),
        AdminAsyncBody(
          loading: _classLoading,
          hasData: _classRoutines.isNotEmpty,
          forbidden: _classForbidden,
          error: _classError,
          empty: _classRoutines.isEmpty,
          emptyMessage: l10n.translate('admin_no_routines'),
          emptyIcon: Icons.calendar_view_week_outlined,
          onRetry: _loadClassRoutines,
          child: AppRefreshable(
            onRefresh: _loadClassRoutines,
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
                  _classRoutines,
                  onTap: canEdit ? (period) => _openRoutineForm(period) : null,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _examRoutineSection(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _classSelector(),
        AdminAsyncBody(
          loading: _examLoading && !_examLoaded,
          hasData: _examRoutines.isNotEmpty,
          forbidden: _examForbidden,
          error: _examError,
          empty: _examRoutines.isEmpty,
          emptyMessage: l10n.translate('admin_no_routines'),
          emptyIcon: Icons.event_note_outlined,
          onRetry: _loadExamRoutines,
          child: AppRefreshable(
            onRefresh: _loadExamRoutines,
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
                _routinesList(_examRoutines),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _routinesList(
    List<AdminRoutinePeriod> routines, {
    void Function(AdminRoutinePeriod)? onTap,
  }) {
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
                ? AppLocalizations.of(context)!.translate('not_available')
                : [
                    if ((period.subjectName ?? '').trim().isNotEmpty)
                      period.subjectName!.trim(),
                    if ((period.className ?? '').trim().isNotEmpty)
                      period.className!.trim(),
                  ].join(' · '),
            subtitle: [
              if ((period.day ?? '').trim().isNotEmpty) period.day!.trim(),
              [
                _shortTime(period.startTime),
                _shortTime(period.endTime),
              ].where((time) => time.isNotEmpty).join(' – '),
              if ((period.teacherName ?? '').trim().isNotEmpty)
                period.teacherName!.trim(),
              if ((period.roomNumber ?? '').trim().isNotEmpty)
                '${AppLocalizations.of(context)!.translate('admin_room')} ${period.roomNumber!.trim()}',
            ].where((part) => part.isNotEmpty).join(' · '),
            onTap: onTap == null ? null : () => onTap(period),
          ),
      ],
    );
  }

  static String _shortTime(String? raw) {
    final value = raw?.trim() ?? '';
    if (value.length >= 5) return value.substring(0, 5);
    return value;
  }

  Widget _diarySection(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _classSelector(),
        AdminAsyncBody(
          loading: _diaryLoading && !_diaryLoaded,
          hasData: _diaries.isNotEmpty,
          forbidden: _diaryForbidden,
          error: _diaryError,
          empty: _diaries.isEmpty,
          emptyMessage: l10n.translate('admin_no_diary_entries'),
          emptyIcon: Icons.menu_book_outlined,
          onRetry: _loadDiaries,
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification.metrics.extentAfter < 200 &&
                  _diaryHasMore &&
                  !_diaryMoreLoading) {
                _loadDiaries(more: true);
              }
              return false;
            },
            child: AppRefreshable(
              onRefresh: _loadDiaries,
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
                      for (final entry in _diaries)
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
      text: _str(current['start_time']) ?? _time(period?.startTime) ?? '',
    );
    _end = TextEditingController(
      text: _str(current['end_time']) ?? _time(period?.endTime) ?? '',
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

  static String? _time(String? value) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) return null;
    return raw.length >= 5 ? raw.substring(0, 5) : raw;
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
      'start_time': start,
      'end_time': end,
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
                    keyboardType: TextInputType.datetime,
                    decoration: InputDecoration(
                      labelText: l10n.translate('admin_start_time'),
                      hintText: '09:00',
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: TextField(
                    controller: _end,
                    keyboardType: TextInputType.datetime,
                    decoration: InputDecoration(
                      labelText: l10n.translate('admin_end_time'),
                      hintText: '09:45',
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
                    label: day,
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
