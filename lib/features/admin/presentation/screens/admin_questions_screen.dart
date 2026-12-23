import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/app_surface_dropdown.dart';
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
import '../widgets/admin_list_ui.dart';

class AdminQuestionsScreen extends StatefulWidget {
  final AdminSession session;
  final AdminV1Service? service;

  const AdminQuestionsScreen({super.key, required this.session, this.service});

  @override
  State<AdminQuestionsScreen> createState() => _AdminQuestionsScreenState();
}

class _AdminQuestionsScreenState extends State<AdminQuestionsScreen> {
  late final AdminV1Service _service;
  final TextEditingController _search = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  Timer? _searchDebounce;
  bool _showSearch = false;
  bool _loading = true;
  bool _loadingMore = false;
  bool _forbidden = false;
  String? _error;
  String? _moreError;
  List<AdminQuestionSummary> _items = const [];
  int _page = 1;
  bool _hasMore = false;
  int _requestToken = 0;
  List<AdminOption> _classes = const [];
  List<AdminOption> _subjects = const [];
  List<AdminOption> _exams = const [];
  String? _classId;
  String? _subjectId;
  String? _examId;
  String? _questionType;
  String? _difficulty;

  static const List<String> _questionTypes = [
    'mcq',
    'true_false',
    'matching',
    'fill_blank',
    'short_answer',
    'math_problem',
    'creative',
    'essay',
  ];
  static const List<String> _difficulties = ['easy', 'medium', 'hard'];

  AdminAccessPolicy get _policy => AdminAccessPolicy(widget.session);
  bool get _canView => canViewAdminQuestions(_policy, AdminAction.view);
  bool get _hasActiveFilters =>
      _classId != null ||
      _subjectId != null ||
      _examId != null ||
      _questionType != null ||
      _difficulty != null;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AdminV1Service();
    _load();
    _loadFilterOptions();
  }

  Future<void> _loadFilterOptions() async {
    if (!_canView) return;
    Future<List<AdminOption>> loadClasses() async {
      try {
        final classes = await _service.getClassBatches();
        return classes
            .map(
              (item) => AdminOption(
                id: item.id,
                label: item.name.isEmpty ? item.id : item.name,
              ),
            )
            .toList(growable: false);
      } catch (_) {
        return const [];
      }
    }

    Future<List<AdminOption>> loadSubjects() async {
      try {
        return await _service.getSubjects();
      } catch (_) {
        return const [];
      }
    }

    Future<List<AdminOption>> loadExams() async {
      try {
        final exams = await _service.getExams();
        return exams
            .map(
              (exam) => AdminOption(
                id: exam.id,
                label: exam.name.isEmpty ? exam.id : exam.name,
              ),
            )
            .toList(growable: false);
      } catch (_) {
        return const [];
      }
    }

    final results = await Future.wait([
      loadClasses(),
      loadSubjects(),
      loadExams(),
    ]);
    if (!mounted) return;
    setState(() {
      _classes = results[0];
      _subjects = results[1];
      _exams = results[2];
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    final next = !_showSearch;
    setState(() => _showSearch = next);
    if (!next) {
      FocusScope.of(context).unfocus();
      _searchDebounce?.cancel();
      if (_search.text.isNotEmpty) {
        _search.clear();
        _load();
      }
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocus.requestFocus();
    });
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) _load();
    });
  }

  void _clearFilters() {
    setState(() {
      _classId = null;
      _subjectId = null;
      _examId = null;
      _questionType = null;
      _difficulty = null;
      _search.clear();
    });
    _load();
  }

  Future<void> _openFilters(AppLocalizations l10n) async {
    final typeOptions = [
      for (final type in _questionTypes)
        AdminOption(id: type, label: _questionTypeLabel(l10n, type)),
    ];
    final difficultyOptions = [
      for (final level in _difficulties)
        AdminOption(id: level, label: _difficultyLabel(l10n, level)),
    ];
    final result = await showAdminFilterSheet<_QuestionFilterResult>(
      context: context,
      builder: (_) => _AdminQuestionsFilterSheet(
        classes: _classes,
        subjects: _subjects,
        exams: _exams,
        types: typeOptions,
        difficulties: difficultyOptions,
        initialClassId: _classId,
        initialSubjectId: _subjectId,
        initialExamId: _examId,
        initialType: _questionType,
        initialDifficulty: _difficulty,
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      _classId = result.classId;
      _subjectId = result.subjectId;
      _examId = result.examId;
      _questionType = result.type;
      _difficulty = result.difficulty;
    });
    _load();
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
    if (more && (_loading || _loadingMore || !_hasMore)) return;
    final requestToken = more ? _requestToken : ++_requestToken;
    final targetPage = more ? _page + 1 : 1;
    setState(() {
      if (more) {
        _loadingMore = true;
        _moreError = null;
      } else {
        _loading = true;
        _loadingMore = false;
        _error = null;
        _moreError = null;
        _forbidden = false;
      }
    });
    try {
      final page = await _service.getQuestions(
        search: _search.text.trim(),
        classId: _classId,
        subjectId: _subjectId,
        examId: _examId,
        questionType: _questionType,
        difficulty: _difficulty,
        page: targetPage,
      );
      if (!mounted || requestToken != _requestToken) return;
      setState(() {
        final base = more ? _items : const <AdminQuestionSummary>[];
        final seen = base.map((item) => item.id).toSet();
        _items = [
          ...base,
          for (final item in page.items)
            if (seen.add(item.id)) item,
        ];
        _page = page.page > 0 ? page.page : targetPage;
        _hasMore = page.hasMore && page.items.isNotEmpty;
        _loading = false;
        _loadingMore = false;
      });
    } catch (error) {
      if (!mounted || requestToken != _requestToken) return;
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

  String? _resolveExamId(AdminQuestionSummary item) {
    final direct = (item.examId ?? '').trim();
    if (direct.isNotEmpty) return direct;
    final name = (item.examName ?? '').trim().toLowerCase();
    if (name.isEmpty) return null;
    for (final option in _exams) {
      if (option.label.trim().toLowerCase() == name) return option.id;
    }
    return null;
  }

  String _questionTypeLabel(AppLocalizations l10n, String? raw) {
    final value = (raw ?? '').trim();
    switch (value) {
      case 'mcq':
        return l10n.translate('admin_type_mcq');
      case 'true_false':
        return l10n.translate('admin_type_true_false');
      case 'matching':
        return l10n.translate('admin_type_matching');
      case 'fill_blank':
        return l10n.translate('admin_type_fill_blank');
      case 'short_answer':
        return l10n.translate('admin_type_short_answer');
      case 'math_problem':
        return l10n.translate('admin_type_math_problem');
      case 'creative':
        return l10n.translate('admin_type_creative');
      case 'essay':
        return l10n.translate('admin_type_essay');
      default:
        return value;
    }
  }

  String _difficultyLabel(AppLocalizations l10n, String? raw) {
    final value = (raw ?? '').trim();
    switch (value) {
      case 'easy':
        return l10n.translate('admin_difficulty_easy');
      case 'medium':
        return l10n.translate('admin_difficulty_medium');
      case 'hard':
        return l10n.translate('admin_difficulty_hard');
      default:
        return value;
    }
  }

  Future<AdminQuestionSummary> _loadQuestionDetail(
    AdminQuestionSummary item,
  ) async {
    var detail = item;
    final examId = _resolveExamId(item);
    if (examId != null && examId.isNotEmpty) {
      try {
        final list = await _service.getExamQuestionDetails(examId);
        for (final candidate in list) {
          if (candidate.id == item.id) {
            detail = AdminQuestionSummary.fromJson({
              ...item.raw,
              ...candidate.raw,
            });
            break;
          }
        }
      } catch (_) {
        detail = item;
      }
    }
    return detail;
  }

  Future<void> _openQuestion(AdminQuestionSummary item) async {
    final l10n = AppLocalizations.of(context)!;
    await guardAdminBottomSheet(
      () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => AdminAsyncSheet<AdminQuestionSummary>(
          initialData: item,
          load: () => _loadQuestionDetail(item),
          builder: (sheetContext, detail) {
            final type = _questionTypeLabel(l10n, detail.type);
            final difficulty = _difficultyLabel(l10n, detail.difficulty);
            return SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.translate('admin_question_details'),
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.inkOf(sheetContext),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    SelectableText(
                      detail.text.isEmpty
                          ? l10n.translate('not_available')
                          : detail.text,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.inkOf(sheetContext),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    _detailRow(
                      sheetContext,
                      l10n.translate('admin_class'),
                      detail.className,
                    ),
                    _detailRow(
                      sheetContext,
                      l10n.translate('admin_subject'),
                      detail.subjectName,
                    ),
                    _detailRow(
                      sheetContext,
                      l10n.translate('admin_filter_exam'),
                      detail.examName,
                    ),
                    _detailRow(
                      sheetContext,
                      l10n.translate('admin_question_type'),
                      type,
                    ),
                    _detailRow(
                      sheetContext,
                      l10n.translate('admin_marks'),
                      detail.marks?.toString(),
                    ),
                    _detailRow(
                      sheetContext,
                      l10n.translate('admin_difficulty'),
                      difficulty,
                    ),
                    _detailRow(
                      sheetContext,
                      l10n.translate('admin_academic_year'),
                      detail.academicYear,
                    ),
                    if (detail.options.isNotEmpty) ...[
                      SizedBox(height: 12.h),
                      Text(
                        l10n.translate('admin_question_options'),
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.inkOf(sheetContext),
                        ),
                      ),
                      SizedBox(height: 6.h),
                      for (final option in detail.options)
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 4.h),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                option.isCorrect
                                    ? Icons.check_circle_rounded
                                    : Icons.circle_outlined,
                                size: 18.sp,
                                color: option.isCorrect
                                    ? AppColors.primary
                                    : AppColors.mutedOf(sheetContext),
                              ),
                              SizedBox(width: 8.w),
                              Expanded(
                                child: SelectableText(
                                  option.text,
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    color: AppColors.inkOf(sheetContext),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                    if ((detail.correctAnswer ?? '').trim().isNotEmpty) ...[
                      SizedBox(height: 12.h),
                      Text(
                        l10n.translate('admin_correct_answer'),
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.inkOf(sheetContext),
                        ),
                      ),
                      SizedBox(height: 4.h),
                      SelectableText(
                        detail.correctAnswer!.trim(),
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: AppColors.inkOf(sheetContext),
                        ),
                      ),
                    ],
                    if ((detail.explanation ?? '').trim().isNotEmpty) ...[
                      SizedBox(height: 12.h),
                      Text(
                        l10n.translate('admin_explanation'),
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.inkOf(sheetContext),
                        ),
                      ),
                      SizedBox(height: 4.h),
                      SelectableText(
                        detail.explanation!.trim(),
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: AppColors.mutedOf(sheetContext),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _detailRow(BuildContext context, String label, String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 104.w,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                color: AppColors.mutedOf(context),
              ),
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.inkOf(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(
            title: l10n.translate('admin_question_bank'),
            actions: [
              AppBarCircleButton(
                key: const ValueKey('admin_questions_search_button'),
                icon: _showSearch ? Icons.close_rounded : Icons.search_rounded,
                tooltip: l10n.translate('admin_search'),
                onTap: _toggleSearch,
              ),
              AdminFilterButton(
                key: const ValueKey('admin_questions_filter_button'),
                tooltip: l10n.translate('admin_filters'),
                active: _hasActiveFilters,
                onTap: () => _openFilters(l10n),
              ),
            ],
          ),
          AdminCollapsibleSearch(
            visible: _showSearch,
            controller: _search,
            focusNode: _searchFocus,
            hintText: l10n.translate('admin_search_questions'),
            onChanged: _onSearchChanged,
          ),
          Expanded(
            child: AdminAsyncBody(
              loading: _loading,
              hasData: _items.isNotEmpty,
              forbidden: _forbidden,
              error: _error,
              empty: _items.isEmpty,
              emptyMessage: l10n.translate('admin_no_questions'),
              emptyIcon: Icons.quiz_outlined,
              onRetry: _load,
              filteredEmpty:
                  _hasActiveFilters || _search.text.trim().isNotEmpty,
              onClearFilters: _clearFilters,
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
                          for (final item in _items)
                            AppListRow(
                              icon: Icons.quiz_outlined,
                              title: item.text.isEmpty
                                  ? l10n.translate('not_available')
                                  : item.text,
                              subtitle: [
                                if ((item.className ?? '').trim().isNotEmpty)
                                  item.className!.trim(),
                                if ((item.subjectName ?? '').trim().isNotEmpty)
                                  item.subjectName!.trim(),
                                if ((item.type ?? '').trim().isNotEmpty)
                                  _questionTypeLabel(l10n, item.type),
                                if ((item.examName ?? '').trim().isNotEmpty)
                                  item.examName!.trim(),
                                if (item.marks != null)
                                  '${item.marks} ${l10n.translate('admin_marks')}',
                              ].join(' · '),
                              onTap: () => _openQuestion(item),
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

class _QuestionFilterResult {
  final String? classId;
  final String? subjectId;
  final String? examId;
  final String? type;
  final String? difficulty;

  const _QuestionFilterResult({
    this.classId,
    this.subjectId,
    this.examId,
    this.type,
    this.difficulty,
  });
}

class _AdminQuestionsFilterSheet extends StatefulWidget {
  final List<AdminOption> classes;
  final List<AdminOption> subjects;
  final List<AdminOption> exams;
  final List<AdminOption> types;
  final List<AdminOption> difficulties;
  final String? initialClassId;
  final String? initialSubjectId;
  final String? initialExamId;
  final String? initialType;
  final String? initialDifficulty;

  const _AdminQuestionsFilterSheet({
    required this.classes,
    required this.subjects,
    required this.exams,
    required this.types,
    required this.difficulties,
    this.initialClassId,
    this.initialSubjectId,
    this.initialExamId,
    this.initialType,
    this.initialDifficulty,
  });

  @override
  State<_AdminQuestionsFilterSheet> createState() =>
      _AdminQuestionsFilterSheetState();
}

class _AdminQuestionsFilterSheetState
    extends State<_AdminQuestionsFilterSheet> {
  String? _classId;
  String? _subjectId;
  String? _examId;
  String? _type;
  String? _difficulty;

  @override
  void initState() {
    super.initState();
    _classId = widget.initialClassId;
    _subjectId = widget.initialSubjectId;
    _examId = widget.initialExamId;
    _type = widget.initialType;
    _difficulty = widget.initialDifficulty;
  }

  bool get _hasFilters =>
      _classId != null ||
      _subjectId != null ||
      _examId != null ||
      _type != null ||
      _difficulty != null;

  Widget _dropdown({
    required String? value,
    required String allLabel,
    required List<AdminOption> options,
    required ValueChanged<String?> onChanged,
  }) {
    final valid = value != null && options.any((option) => option.id == value);
    return AppSurfaceDropdown<String>(
      value: valid ? value : '',
      hint: allLabel,
      items: [
        DropdownMenuItem(value: '', child: Text(allLabel)),
        for (final option in options)
          DropdownMenuItem(
            value: option.id,
            child: Text(
              option.label.isEmpty ? option.id : option.label,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: (selected) {
        final normalized = (selected ?? '').trim();
        onChanged(normalized.isEmpty ? null : normalized);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AdminFilterSheetFrame(
      title: l10n.translate('admin_filters'),
      onClear: _hasFilters
          ? () => setState(() {
              _classId = null;
              _subjectId = null;
              _examId = null;
              _type = null;
              _difficulty = null;
            })
          : null,
      onApply: () => Navigator.of(context).pop(
        _QuestionFilterResult(
          classId: _classId,
          subjectId: _subjectId,
          examId: _examId,
          type: _type,
          difficulty: _difficulty,
        ),
      ),
      children: [
        _dropdown(
          value: _classId,
          allLabel: l10n.translate('admin_all_class_batches'),
          options: widget.classes,
          onChanged: (value) => setState(() => _classId = value),
        ),
        SizedBox(height: 12.h),
        _dropdown(
          value: _subjectId,
          allLabel: l10n.translate('admin_subject'),
          options: widget.subjects,
          onChanged: (value) => setState(() => _subjectId = value),
        ),
        SizedBox(height: 12.h),
        _dropdown(
          value: _examId,
          allLabel: l10n.translate('admin_all_exams'),
          options: widget.exams,
          onChanged: (value) => setState(() => _examId = value),
        ),
        SizedBox(height: 12.h),
        _dropdown(
          value: _type,
          allLabel: l10n.translate('admin_all_question_types'),
          options: widget.types,
          onChanged: (value) => setState(() => _type = value),
        ),
        SizedBox(height: 12.h),
        _dropdown(
          value: _difficulty,
          allLabel: l10n.translate('admin_all_difficulties'),
          options: widget.difficulties,
          onChanged: (value) => setState(() => _difficulty = value),
        ),
      ],
    );
  }
}
