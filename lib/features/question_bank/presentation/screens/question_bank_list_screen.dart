/// Question Bank List Screen
/// Main screen showing all questions with filtering, search, and CRUD operations

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/widgets/app_circular_fab.dart';
import '../../../../shared/widgets/app_collapsible_search.dart';
import '../../../../shared/widgets/app_filter_button.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../../../shared/widgets/modern_alert.dart';
import '../../data/models/question_model.dart';
import '../../data/services/question_bank_api_service.dart';
import '../../presentation/providers/question_bank_list_provider.dart';
import '../../utils/question_bank_translations.dart';
import '../widgets/filter_bottom_sheet.dart';
import '../widgets/question_card.dart';
import '../../../admin/presentation/widgets/admin_list_ui.dart';

class QuestionBankListScreen extends StatefulWidget {
  const QuestionBankListScreen({super.key});

  @override
  State<QuestionBankListScreen> createState() => _QuestionBankListScreenState();
}

class _QuestionBankListScreenState extends State<QuestionBankListScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _searchDebounce;
  bool _isSearchExpanded = false;
  bool _waitingForInitialLoad = true;

  bool get _isBangla {
    final locale = Localizations.localeOf(context);
    return locale.languageCode == 'bn';
  }

  String _t(String key) => QuestionBankTranslations.t(key, _isBangla);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await _checkAuthAndLoadData();
      } finally {
        if (mounted) setState(() => _waitingForInitialLoad = false);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _searchDebounce?.cancel();
    super.dispose();
  }

  Future<void> _checkAuthAndLoadData() async {
    if (!mounted) return;
    final listProvider = context.read<QuestionBankListProvider>();
    await listProvider.fetchMetadata();
    await listProvider.fetchQuestions(refresh: true);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      final listProvider = context.read<QuestionBankListProvider>();
      if (listProvider.hasMore && !listProvider.isMoreLoading) {
        _loadMore();
      }
    }
  }

  Future<void> _loadMore() async {
    try {
      await context.read<QuestionBankListProvider>().fetchQuestions();
    } on SessionExpiredException {
      _handleSessionExpiry();
    }
  }

  Future<void> _refresh() async {
    try {
      await context.read<QuestionBankListProvider>().fetchQuestions(
        refresh: true,
      );
    } on SessionExpiredException {
      _handleSessionExpiry();
    }
  }

  void _handleSessionExpiry() {
    if (mounted) context.pop();
  }

  void _toggleSearch() {
    setState(() {
      _isSearchExpanded = !_isSearchExpanded;

      if (_isSearchExpanded) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _searchFocusNode.requestFocus();
        });
      } else {
        _searchController.clear();
        context.read<QuestionBankListProvider>().updateSearchQuery('');
        _searchFocusNode.unfocus();
      }
    });
  }

  void _onSearchChanged(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      context.read<QuestionBankListProvider>().updateSearchQuery(query);
    });
  }

  void _showFilters() {
    guardAdminBottomSheet(
      () => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => const FilterBottomSheet(),
      ),
    );
  }

  Future<void> _deleteQuestion(Question question) async {
    final listProvider = context.read<QuestionBankListProvider>();

    final confirmed = await _showDeleteConfirmation(question);
    if (!confirmed) return;

    try {
      final success = await listProvider.deleteQuestion(question.id!);
      if (success && mounted) {
        _showUndoSnackBar();
      }
    } on SessionExpiredException {
      _handleSessionExpiry();
    }
  }

  Future<bool> _showDeleteConfirmation(Question question) async {
    bool? confirmed = false;

    await ModernAlert.show(
      context: context,
      type: AlertType.warning,
      title: _t('qb_delete_title'),
      message:
          '${_t('qb_delete_confirm')}\n\n${question.previewText}\n\n${_t('qb_delete_warning')}',
      confirmText: _t('qb_delete'),
      cancelText: _t('qb_cancel'),
      onConfirm: () {
        confirmed = true;
      },
      onCancel: () {
        confirmed = false;
      },
    );

    return confirmed ?? false;
  }

  void _showUndoSnackBar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_t('qb_deleted')),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(16.w),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<QuestionBankListProvider>(
      builder: (context, provider, child) {
        final hasQuestions = provider.questions.isNotEmpty;

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: Column(
            children: [
              _buildCustomAppBar(),
              _buildSearchBar(),
              Expanded(child: _buildBody(provider)),
            ],
          ),
          floatingActionButton: hasQuestions
              ? AppCircularFab(
                  key: const ValueKey('teacher_question_bank_add_button'),
                  tooltip: _t('qb_create'),
                  onPressed: () => context.push('/question-bank/create'),
                )
              : null,
        );
      },
    );
  }

  Widget _buildBody(QuestionBankListProvider provider) {
    // Show loading state before any load attempt
    if (provider.questions.isEmpty &&
        (_waitingForInitialLoad ||
            !provider.hasAttemptedLoad ||
            provider.isLoading) &&
        provider.errorMessage == null) {
      return _buildLoadingState();
    }

    if (provider.errorMessage != null && provider.questions.isEmpty) {
      return _buildErrorState(provider.errorMessage!);
    }

    if (provider.isEmpty) {
      return _buildEmptyState();
    }

    if (provider.questions.isEmpty &&
        (provider.hasActiveFilters ||
            provider.filterState.searchQuery.isNotEmpty)) {
      return _buildSearchEmptyState();
    }

    return _buildQuestionList(provider);
  }

  Widget _buildSearchBar() {
    return AppCollapsibleSearch(
      visible: _isSearchExpanded,
      controller: _searchController,
      focusNode: _searchFocusNode,
      hintText: _t('qb_search'),
      onChanged: _onSearchChanged,
    );
  }

  Widget _buildCustomAppBar() {
    final listProvider = context.watch<QuestionBankListProvider>();
    final l10n = AppLocalizations.of(context)!;

    return CustomAppBar(
      title: _t('qb_title'),
      subtitle: l10n.translate('browse_questions'),
      actions: [
        AppBarCircleButton(
          key: const ValueKey('teacher_question_bank_search_button'),
          icon: _isSearchExpanded ? Icons.close_rounded : Icons.search_rounded,
          tooltip: l10n.translate('admin_search'),
          onTap: _toggleSearch,
        ),
        AppFilterButton(
          key: const ValueKey('teacher_question_bank_filter_button'),
          tooltip: l10n.translate('admin_filters'),
          active: listProvider.hasActiveFilters,
          onTap: _showFilters,
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return LoadingShimmer.alignedList(itemCount: 5, itemHeight: 120);
  }

  Widget _buildErrorState(String error) {
    return AppRefreshable(
      onRefresh: _refresh,
      child: ErrorState(message: error, onRetry: _refresh),
    );
  }

  Widget _buildEmptyState() {
    return AppRefreshable(
      onRefresh: _refresh,
      child: EmptyState(
        icon: Icons.menu_book_outlined,
        message: _t('qb_empty'),
        subMessage: _t('qb_empty_subtitle'),
        actionLabel: _t('qb_create'),
        onAction: () => context.push('/question-bank/create'),
      ),
    );
  }

  Widget _buildSearchEmptyState() {
    final l10n = AppLocalizations.of(context)!;
    return AppRefreshable(
      onRefresh: _refresh,
      child: EmptyState(
        icon: Icons.search_off_rounded,
        message: l10n.translate('no_search_results'),
      ),
    );
  }

  Widget _buildQuestionList(QuestionBankListProvider provider) {
    return Column(
      children: [
        if (provider.isLoading)
          LinearProgressIndicator(
            minHeight: 2.h,
            color: AppColors.primary,
            backgroundColor: AppColors.borderOf(context),
          ),
        Expanded(
          child: AppRefreshable(
            onRefresh: _refresh,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              controller: _scrollController,
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 96.h),
              itemCount:
                  provider.questions.length + (provider.isMoreLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == provider.questions.length) {
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                  );
                }

                final question = provider.questions[index];
                return Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: QuestionCard(
                    question: question,
                    onTap: () =>
                        context.push('/question-bank/detail/${question.id}'),
                    onEdit: () =>
                        context.push('/question-bank/edit/${question.id}'),
                    onDuplicate: () => context.push(
                      '/question-bank/create',
                      extra: {'duplicate': question},
                    ),
                    onDelete: () => _deleteQuestion(question),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
