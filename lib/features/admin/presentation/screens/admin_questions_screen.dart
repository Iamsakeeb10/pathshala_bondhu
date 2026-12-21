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
  bool _loading = true;
  bool _loadingMore = false;
  bool _forbidden = false;
  String? _error;
  String? _moreError;
  List<AdminQuestionSummary> _allItems = const [];
  List<AdminQuestionSummary> _items = const [];
  bool _hasMore = false;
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
    _search.dispose();
    super.dispose();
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
      if (more) {
        if (!mounted) return;
        setState(() {
          _loadingMore = false;
          _hasMore = false;
          _loading = false;
          _applyLocalFilters();
        });
        return;
      }
      final loaded = <AdminQuestionSummary>[];
      final seen = <String>{};
      var pageNumber = 1;
      var hasMorePages = true;
      while (hasMorePages && pageNumber <= 50) {
        final page = await _service.getQuestions(page: pageNumber);
        for (final item in page.items) {
          if (seen.add(item.id)) loaded.add(item);
        }
        hasMorePages =
            page.hasMore && page.items.isNotEmpty && page.page >= pageNumber;
        pageNumber++;
      }
      if (!mounted) return;
      setState(() {
        _allItems = loaded;
        _hasMore = false;
        _loading = false;
        _loadingMore = false;
        _applyLocalFilters();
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

  void _applyLocalFilters() {
    final query = _search.text.trim().toLowerCase();
    _items = _allItems
        .where((item) {
          if (_classId != null && (item.classId ?? '') != _classId)
            return false;
          if (_subjectId != null && (item.subjectId ?? '') != _subjectId) {
            return false;
          }
          if (_examId != null && (item.examId ?? '') != _examId) return false;
          if (_questionType != null && (item.type ?? '') != _questionType) {
            return false;
          }
          if (_difficulty != null && (item.difficulty ?? '') != _difficulty) {
            return false;
          }
          if (query.isEmpty) return true;
          return [
            item.text,
            item.className ?? '',
            item.subjectName ?? '',
            item.examName ?? '',
            item.type ?? '',
            item.difficulty ?? '',
          ].join(' ').toLowerCase().contains(query);
        })
        .toList(growable: false);
  }

  void _applyFilter(VoidCallback update) {
    setState(() {
      update();
      _applyLocalFilters();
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
      _applyLocalFilters();
    });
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

  Future<void> _openQuestion(AdminQuestionSummary item) async {
    var detail = item;
    final examId = item.examId;
    if (examId != null && examId.isNotEmpty) {
      try {
        final list = await _service.getExamQuestionDetails(examId);
        for (final candidate in list) {
          if (candidate.id == item.id) {
            detail = candidate;
            break;
          }
        }
      } catch (_) {
        detail = item;
      }
    }
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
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

  Widget _filterDropdown({
    required String? value,
    required String allLabel,
    required List<AdminOption> options,
    required ValueChanged<String?> onChanged,
  }) {
    return AppSurfaceDropdown<String>(
      value: value ?? '',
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
      onChanged: (selected) =>
          onChanged((selected ?? '').isEmpty ? null : selected),
    );
  }

  Widget _filterPanel(AppLocalizations l10n) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 4.h),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _filterDropdown(
                  value: _classId,
                  allLabel: l10n.translate('admin_all_class_batches'),
                  options: _classes,
                  onChanged: (value) => _applyFilter(() => _classId = value),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: _filterDropdown(
                  value: _subjectId,
                  allLabel: l10n.translate('admin_subject'),
                  options: _subjects,
                  onChanged: (value) => _applyFilter(() => _subjectId = value),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(
                child: _filterDropdown(
                  value: _examId,
                  allLabel: l10n.translate('admin_all_exams'),
                  options: _exams,
                  onChanged: (value) => _applyFilter(() => _examId = value),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: _filterDropdown(
                  value: _questionType,
                  allLabel: l10n.translate('admin_all_question_types'),
                  options: [
                    for (final type in _questionTypes)
                      AdminOption(
                        id: type,
                        label: _questionTypeLabel(l10n, type),
                      ),
                  ],
                  onChanged: (value) =>
                      _applyFilter(() => _questionType = value),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(
                child: _filterDropdown(
                  value: _difficulty,
                  allLabel: l10n.translate('admin_all_difficulties'),
                  options: [
                    for (final level in _difficulties)
                      AdminOption(
                        id: level,
                        label: _difficultyLabel(l10n, level),
                      ),
                  ],
                  onChanged: (value) => _applyFilter(() => _difficulty = value),
                ),
              ),
              if (_hasActiveFilters) ...[
                SizedBox(width: 8.w),
                TextButton(
                  onPressed: _clearFilters,
                  child: Text(l10n.translate('admin_clear_filters')),
                ),
              ],
            ],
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
          CustomAppBar(title: l10n.translate('admin_question_bank')),
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 4.h),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _load(),
              decoration: InputDecoration(
                hintText: l10n.translate('admin_search_questions'),
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _search.clear();
                          setState(_applyLocalFilters);
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
          ),
          _filterPanel(l10n),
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
                                  item.type!.trim(),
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
