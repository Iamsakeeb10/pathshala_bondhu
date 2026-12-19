/// Question Bank List Screen
/// Main screen showing all questions with filtering, search, and CRUD operations

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/app_search_field.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../../../shared/widgets/modern_alert.dart';
import '../../data/models/question_model.dart';
import '../../data/services/question_bank_api_service.dart';
import '../../presentation/providers/question_bank_auth_provider.dart';
import '../../presentation/providers/question_bank_list_provider.dart';
import '../../utils/question_bank_translations.dart';
import '../widgets/filter_bottom_sheet.dart';
import '../widgets/question_card.dart';
import 'question_bank_auth_modal.dart';

class QuestionBankListScreen extends StatefulWidget {
  const QuestionBankListScreen({super.key});

  @override
  State<QuestionBankListScreen> createState() => _QuestionBankListScreenState();
}

class _QuestionBankListScreenState extends State<QuestionBankListScreen>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _searchDebounce;
  bool _isSearchExpanded = false;
  late AnimationController _searchAnimationController;

  bool get _isBangla {
    final locale = Localizations.localeOf(context);
    return locale.languageCode == 'bn';
  }

  String _t(String key) => QuestionBankTranslations.t(key, _isBangla);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _searchAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAuthAndLoadData();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _searchDebounce?.cancel();
    _searchAnimationController.dispose();
    super.dispose();
  }

  Future<void> _checkAuthAndLoadData() async {
    final authProvider = context.read<QuestionBankAuthProvider>();

    // Check existing session
    await authProvider.checkSession();

    if (!authProvider.isAuthenticated) {
      // Show auth modal
      if (!mounted) return;
      final success = await QuestionBankAuthModal.show(context);
      if (!success) {
        if (!mounted) return;
        context.pop();
        return;
      }
    }

    // Load questions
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

  void _handleSessionExpiry() async {
    final authProvider = context.read<QuestionBankAuthProvider>();
    authProvider.handleSessionExpiry();

    // Show auth modal again
    final success = await QuestionBankAuthModal.show(context);
    if (success) {
      _refresh();
    } else {
      if (mounted) context.pop();
    }
  }

  void _toggleSearch() {
    setState(() {
      _isSearchExpanded = !_isSearchExpanded;

      if (_isSearchExpanded) {
        _searchAnimationController.forward();
        // Request focus after animation starts
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _searchFocusNode.requestFocus();
        });
      } else {
        _searchAnimationController.reverse();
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
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const FilterBottomSheet(),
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

  void _showLogoutConfirmation() async {
    await ModernAlert.show(
      context: context,
      type: AlertType.warning,
      title: _t('qb_logout_title'),
      message: _t('qb_logout_confirm'),
      confirmText: _t('qb_logout'),
      cancelText: _t('qb_cancel'),
      onConfirm: () async {
        if (mounted) {
          await context.read<QuestionBankAuthProvider>().logout();
          if (mounted) context.pop();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Consumer<QuestionBankListProvider>(
      builder: (context, provider, child) {
        final hasQuestions = provider.questions.isNotEmpty;

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: Column(
            children: [
              _buildCustomAppBar(isDark),
              _buildSearchBar(),
              Expanded(child: _buildBody(provider)),
            ],
          ),
          floatingActionButton: hasQuestions
              ? _buildFloatingActionButton()
              : null,
        );
      },
    );
  }

  Widget _buildBody(QuestionBankListProvider provider) {
    // Show loading state before any load attempt
    if (!provider.hasAttemptedLoad) {
      return _buildLoadingState();
    }

    if (provider.isLoading && provider.questions.isEmpty) {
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

  Widget _buildFloatingActionButton() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: const [],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push('/question-bank/create'),
          borderRadius: BorderRadius.circular(16.r),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add, color: Colors.white, size: 24.sp),
                SizedBox(width: 8.w),
                Text(
                  _t('qb_create'),
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return SizeTransition(
      sizeFactor: CurvedAnimation(
        parent: _searchAnimationController,
        curve: Curves.easeInOut,
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 8.h),
        child: AppSearchField(
          controller: _searchController,
          hintText: _t('qb_search'),
          onChanged: _onSearchChanged,
          onClear: () {
            context.read<QuestionBankListProvider>().updateSearchQuery('');
            _searchFocusNode.unfocus();
          },
        ),
      ),
    );
  }

  Widget _buildCustomAppBar(bool isDark) {
    final listProvider = context.watch<QuestionBankListProvider>();

    return CustomAppBar(
      title: _t('qb_title'),
      actions: [
        IconAction(
          icon: _isSearchExpanded ? Icons.close : Icons.search,
          onTap: _toggleSearch,
        ),
        SizedBox(width: 8.w),
        Stack(
          clipBehavior: Clip.none,
          children: [
            IconAction(icon: Icons.filter_list, onTap: _showFilters),
            if (listProvider.hasActiveFilters)
              Positioned(
                right: 2.w,
                top: 2.h,
                child: Container(
                  width: 10.w,
                  height: 10.w,
                  decoration: BoxDecoration(
                    color: AppColors.error,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.surfaceOf(context),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
          ],
        ),
        SizedBox(width: 8.w),
        _buildMoreMenu(isDark),
      ],
    );
  }

  Widget _buildMoreMenu(bool isDark) {
    return PopupMenuButton<String>(
      onSelected: (value) {
        if (value == 'logout') {
          _showLogoutConfirmation();
        }
      },
      icon: Container(
        width: 40.w,
        height: 40.w,
        decoration: BoxDecoration(
          color: AppColors.surfaceOf(context),
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.borderOf(context)),
        ),
        child: Icon(
          Icons.more_vert,
          color: AppColors.inkOf(context),
          size: 18.sp,
        ),
      ),
      color: AppColors.surfaceOf(context),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'logout',
          child: Row(
            children: [
              const Icon(Icons.logout, color: AppColors.error),
              SizedBox(width: 12.w),
              Text(
                _t('qb_logout'),
                style: TextStyle(color: AppColors.inkOf(context)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: LoadingShimmer.list(itemCount: 5, itemHeight: 120),
    );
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
    return RefreshIndicator(
      onRefresh: _refresh,
      color: AppColors.primary,
      child: ListView.builder(
        controller: _scrollController,
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 96.h),
        itemCount: provider.questions.length + (provider.isMoreLoading ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == provider.questions.length) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: 16.h),
              child: const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            );
          }

          final question = provider.questions[index];
          return Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: QuestionCard(
              question: question,
              onTap: () => context.push('/question-bank/detail/${question.id}'),
              onEdit: () => context.push('/question-bank/edit/${question.id}'),
              onDelete: () => _deleteQuestion(question),
            ),
          );
        },
      ),
    );
  }
}
