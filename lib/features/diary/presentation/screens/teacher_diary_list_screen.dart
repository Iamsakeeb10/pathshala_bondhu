import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/localization/ui_message_localizer.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_circular_fab.dart';
import '../../../../shared/widgets/app_collapsible_search.dart';
import '../../../../shared/widgets/app_filter_button.dart';
import '../../../../shared/widgets/app_filter_chip.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/dashboard_widgets.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../../../shared/widgets/modern_alert.dart';
import '../../data/models/teacher_diary_model.dart';
import '../../provider/teacher_diary_provider.dart';
import '../../utils/diary_attachment.dart';
import '../widgets/diary_filter_sheet.dart';

class TeacherDiaryListScreen extends StatefulWidget {
  final bool asTab;

  const TeacherDiaryListScreen({super.key, this.asTab = false});

  @override
  State<TeacherDiaryListScreen> createState() => _TeacherDiaryListScreenState();
}

class _TeacherDiaryListScreenState extends State<TeacherDiaryListScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  String _searchQuery = '';
  bool _showSearch = false;
  bool _waitingForInitialLoad = true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<TeacherDiaryProvider>();
      try {
        await Future.wait([
          provider.fetchDiaries(refresh: true),
          if (provider.classes.isEmpty || provider.sessions.isEmpty)
            provider.fetchMetadata(),
        ]);
      } finally {
        if (mounted) setState(() => _waitingForInitialLoad = false);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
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

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<TeacherDiaryProvider>().fetchDiaries();
    }
  }

  Future<void> _refresh() async {
    await context.read<TeacherDiaryProvider>().fetchDiaries(refresh: true);
  }

  Future<void> _showFilters() async {
    final provider = context.read<TeacherDiaryProvider>();
    if (provider.classes.isEmpty || provider.sessions.isEmpty) {
      await provider.fetchMetadata();
      if (!mounted) return;
    }
    final result = await showModalBottomSheet<TeacherDiaryFilter>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceOf(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => DiaryFilterSheet(
        classes: provider.classes,
        sessions: provider.sessions,
        initial: provider.filter,
      ),
    );
    if (result == null || !mounted) return;
    await provider.applyFilters(result);
  }

  List<TeacherDiary> _filterDiaries(List<TeacherDiary> diaries) {
    if (_searchQuery.isEmpty) return diaries;

    return diaries.where((diary) {
      final titleLower = diary.title.toLowerCase();
      final queryLower = _searchQuery.toLowerCase();
      final subject = diary.subject?.name.toLowerCase() ?? '';
      final className = diary.diaryClass?.name.toLowerCase() ?? '';

      return titleLower.contains(queryLower) ||
          subject.contains(queryLower) ||
          className.contains(queryLower);
    }).toList();
  }

  void _confirmDelete(BuildContext context, int id) {
    final localizations = AppLocalizations.of(context)!;
    ModernAlert.show(
      context: context,
      type: AlertType.warning,
      title: localizations.translate('delete_diary'),
      message: localizations.translate('delete_diary_confirmation'),
      confirmText: localizations.translate('delete'),
      cancelText: localizations.translate('cancel'),
      onConfirm: () async {
        final messenger = ScaffoldMessenger.of(context);
        try {
          await context.read<TeacherDiaryProvider>().deleteDiary(id);
          if (context.mounted) {
            ModernAlert.show(
              context: context,
              type: AlertType.success,
              title: localizations.translate('success'),
              message: localizations.translate('diary_deleted_successfully'),
              confirmText: localizations.translate('ok'),
            );
          }
        } catch (e) {
          messenger.showSnackBar(
            SnackBar(
              content: Text(
                context.mounted
                    ? localizeUiMessage(context, e.toString())
                    : e.toString(),
              ),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      floatingActionButton: AppCircularFab(
        key: const ValueKey('teacher_diary_add_button'),
        tooltip: localizations.translate('add_diary'),
        onPressed: () => context.push('/teacher/diaries/create'),
      ),
      body: Column(
        children: [
          CustomAppBar(
            title: localizations.translate('class_diary'),
            subtitle: localizations.translate('diary_tab_subtitle'),
            showBackButton: !widget.asTab,
            actions: [
              AppBarCircleButton(
                key: const ValueKey('teacher_diary_search_button'),
                icon: _showSearch ? Icons.close_rounded : Icons.search_rounded,
                tooltip: localizations.translate('admin_search'),
                onTap: _toggleSearch,
              ),
              Consumer<TeacherDiaryProvider>(
                builder: (context, provider, _) => AppFilterButton(
                  key: const ValueKey('teacher_diary_filter_button'),
                  tooltip: localizations.translate('admin_filters'),
                  active: provider.hasActiveFilters,
                  onTap: _showFilters,
                ),
              ),
            ],
          ),
          AppCollapsibleSearch(
            visible: _showSearch,
            controller: _searchController,
            focusNode: _searchFocus,
            hintText: localizations.translate('search_diaries'),
            onChanged: (value) => setState(() => _searchQuery = value),
          ),
          _buildHeader(context, localizations),
          Expanded(
            child: Consumer<TeacherDiaryProvider>(
              builder: (context, provider, child) {
                if (provider.diaries.isEmpty &&
                    (_waitingForInitialLoad || provider.isLoading) &&
                    provider.errorMessage == null) {
                  return LoadingShimmer.alignedList(
                    itemCount: 5,
                    itemHeight: 96,
                  );
                }

                if (provider.errorMessage != null && provider.diaries.isEmpty) {
                  return AppRefreshable(
                    onRefresh: _refresh,
                    child: _buildErrorState(localizations, provider),
                  );
                }

                if (provider.diaries.isEmpty) {
                  if (provider.hasActiveFilters) {
                    return _buildNoFilterResults(localizations, provider);
                  }
                  return AppRefreshable(
                    onRefresh: _refresh,
                    child: _buildEmptyState(localizations),
                  );
                }

                final filteredDiaries = _filterDiaries(provider.diaries);

                if (filteredDiaries.isEmpty && _searchQuery.isNotEmpty) {
                  return AppRefreshable(
                    onRefresh: _refresh,
                    child: _buildNoSearchResults(localizations),
                  );
                }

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
                        child: ListView.separated(
                          controller: _scrollController,
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 96.h),
                          itemCount:
                              filteredDiaries.length +
                              (provider.isMoreLoading && _searchQuery.isEmpty
                                  ? 1
                                  : 0),
                          separatorBuilder: (context, index) =>
                              SizedBox(height: 10.h),
                          itemBuilder: (context, index) {
                            if (index == filteredDiaries.length) {
                              return Center(
                                child: Padding(
                                  padding: EdgeInsets.all(16.h),
                                  child: CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      AppColors.primary,
                                    ),
                                    strokeWidth: 2.5,
                                  ),
                                ),
                              );
                            }
                            return _buildDiaryCard(
                              filteredDiaries[index],
                              localizations,
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations localizations) {
    return Consumer<TeacherDiaryProvider>(
      builder: (context, provider, _) {
        if (!provider.hasActiveFilters) return const SizedBox.shrink();
        return Padding(
          padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
          child: _buildActiveFilters(provider, localizations),
        );
      },
    );
  }

  Widget _buildActiveFilters(
    TeacherDiaryProvider provider,
    AppLocalizations localizations,
  ) {
    if (!provider.hasActiveFilters) return const SizedBox.shrink();
    final filter = provider.filter;
    final chips = <Widget>[];
    if (filter.classId != null) {
      final label = _className(provider, filter.classId!);
      if (label != null) {
        chips.add(
          AppFilterChip(label: label, selected: true, onTap: _showFilters),
        );
      }
    }
    if (filter.academicSessionId != null) {
      final label = _sessionTitle(provider, filter.academicSessionId!);
      if (label != null) {
        chips.add(
          AppFilterChip(label: label, selected: true, onTap: _showFilters),
        );
      }
    }
    if ((filter.status ?? '').isNotEmpty) {
      chips.add(
        AppFilterChip(
          label: filter.status == 'published'
              ? localizations.translate('published')
              : localizations.translate('draft'),
          selected: true,
          onTap: _showFilters,
        ),
      );
    }
    if (filter.fromDate != null || filter.toDate != null) {
      final from = filter.fromDate == null
          ? ''
          : DateFormat('dd MMM').format(filter.fromDate!);
      final to = filter.toDate == null
          ? ''
          : DateFormat('dd MMM').format(filter.toDate!);
      final label = [from, to].where((value) => value.isNotEmpty).join(' - ');
      chips.add(
        AppFilterChip(label: label, selected: true, onTap: _showFilters),
      );
    }
    return Padding(
      padding: EdgeInsets.only(top: 12.h),
      child: Row(
        children: [
          Expanded(child: AppFilterChipRow(children: chips)),
          SizedBox(width: 8.w),
          TextButton(
            onPressed: provider.clearFilters,
            child: Text(localizations.translate('clear')),
          ),
        ],
      ),
    );
  }

  String? _className(TeacherDiaryProvider provider, int id) {
    for (final item in provider.classes) {
      if (item.id == id) return item.name;
    }
    return null;
  }

  String? _sessionTitle(TeacherDiaryProvider provider, int id) {
    for (final item in provider.sessions) {
      if (item.id == id) return item.title;
    }
    return null;
  }

  Widget _buildDiaryCard(TeacherDiary diary, AppLocalizations localizations) {
    bool isPublished = diary.status.toLowerCase() == 'published';

    return Container(
      decoration: dashboardCardDecoration(context),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            context.push('/teacher/diaries/${diary.id}');
          },
          borderRadius: BorderRadius.circular(16.r),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with title and menu
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        diary.title,
                        style: TextStyle(
                          fontSize: 17.sp,
                          fontWeight: FontWeight.bold,
                          color:
                              Theme.of(context).textTheme.titleLarge?.color ??
                              AppColors.textPrimary,
                          letterSpacing: -0.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    _buildOptionsMenu(diary),
                  ],
                ),
                if ((diary.description ?? '').trim().isNotEmpty) ...[
                  SizedBox(height: 8.h),
                  Text(
                    diary.description!.trim(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.sp,
                      height: 1.4,
                      color:
                          Theme.of(context).textTheme.bodySmall?.color ??
                          AppColors.textSecondary,
                    ),
                  ),
                ],

                SizedBox(height: 14.h),

                // Status and Class badges
                Row(
                  children: [
                    _buildStatusBadge(isPublished, diary.status),
                    SizedBox(width: 10.w),
                    Flexible(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.class_outlined,
                              size: 14.sp,
                              color: AppColors.primary,
                            ),
                            SizedBox(width: 5.w),
                            Flexible(
                              child: Text(
                                diary.diaryClass?.name ??
                                    localizations.translate('unknown'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 14.h),
                Divider(color: AppColors.borderOf(context), height: 1),
                SizedBox(height: 12.h),

                // Subject and Date info
                Row(
                  children: [
                    Icon(
                      Icons.book_outlined,
                      size: 16.sp,
                      color:
                          Theme.of(context).textTheme.bodySmall?.color ??
                          AppColors.textSecondary,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        diary.subject?.name ??
                            '${localizations.translate('unknown')} ${localizations.translate('subject')}',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color:
                              Theme.of(context).textTheme.bodySmall?.color ??
                              AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 10.h),

                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 14.sp,
                      color:
                          Theme.of(context).textTheme.bodySmall?.color ??
                          AppColors.textSecondary,
                    ),
                    SizedBox(width: 8.w),
                    Flexible(
                      child: Text(
                        _formatDate(diary.diaryDate),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.sp,
                          color:
                              Theme.of(context).textTheme.bodySmall?.color ??
                              AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (diary.academicSession != null) ...[
                      SizedBox(width: 12.w),
                      Container(
                        width: 4.w,
                        height: 4.w,
                        decoration: BoxDecoration(
                          color: AppColors.mutedOf(context),
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          diary.academicSession!.title,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: AppColors.mutedOf(context),
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
                if ((diary.attachment ?? '').trim().isNotEmpty) ...[
                  SizedBox(height: 8.h),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () =>
                          openDiaryAttachment(context, diary.attachment),
                      icon: Icon(Icons.attach_file_rounded, size: 16.sp),
                      label: Text(localizations.translate('open_attachment')),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOptionsMenu(TeacherDiary diary) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.lightSage,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: PopupMenuButton<String>(
        onSelected: (value) {
          if (value == 'edit') {
            context.push('/teacher/diaries/edit/${diary.id}', extra: diary);
          } else if (value == 'delete') {
            _confirmDelete(context, diary.id);
          }
        },
        itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
          PopupMenuItem<String>(
            value: 'edit',
            child: Row(
              children: [
                Icon(
                  Icons.edit_outlined,
                  size: 18.sp,
                  color: AppColors.primary,
                ),
                SizedBox(width: 12.w),
                Text(
                  AppLocalizations.of(context)!.translate('edit'),
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color:
                        Theme.of(context).textTheme.bodyLarge?.color ??
                        AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuItem<String>(
            value: 'delete',
            child: Row(
              children: [
                Icon(
                  Icons.delete_outline_rounded,
                  size: 18.sp,
                  color: AppColors.error,
                ),
                SizedBox(width: 12.w),
                Text(
                  AppLocalizations.of(context)!.translate('delete'),
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.error,
                  ),
                ),
              ],
            ),
          ),
        ],
        icon: Icon(
          Icons.more_vert_rounded,
          size: 20.sp,
          color: AppColors.primary,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
        offset: Offset(0, 8.h),
      ),
    );
  }

  Widget _buildStatusBadge(bool isPublished, String statusText) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: isPublished
            ? AppColors.success.withValues(alpha: 0.12)
            : AppColors.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: isPublished
              ? AppColors.success.withValues(alpha: 0.3)
              : AppColors.warning.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6.w,
            height: 6.w,
            decoration: BoxDecoration(
              color: isPublished ? AppColors.success : AppColors.warning,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 6.w),
          Text(
            statusText.toUpperCase(),
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.bold,
              color: isPublished ? AppColors.success : AppColors.warning,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations localizations) {
    return EmptyState(
      icon: Icons.book_outlined,
      message: localizations.translate('no_diaries_yet'),
      subMessage: localizations.translate('start_creating_diaries'),
    );
  }

  Widget _buildErrorState(
    AppLocalizations localizations,
    TeacherDiaryProvider provider,
  ) {
    return ErrorState(
      message:
          provider.errorMessage ??
          localizations.translate('error_loading_diaries'),
      onRetry: _refresh,
    );
  }

  Widget _buildNoSearchResults(AppLocalizations localizations) {
    return EmptyState(
      icon: Icons.search_off_rounded,
      message: localizations.translate('no_search_results'),
      subMessage: localizations.translate('try_different_keywords'),
    );
  }

  Widget _buildNoFilterResults(
    AppLocalizations localizations,
    TeacherDiaryProvider provider,
  ) {
    return AppRefreshable(
      onRefresh: _refresh,
      child: EmptyState(
        icon: Icons.filter_alt_off_outlined,
        message: localizations.translate('no_search_results'),
        subMessage: localizations.translate('try_different_keywords'),
        actionLabel: localizations.translate('admin_clear_filters'),
        onAction: provider.clearFilters,
      ),
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd MMM, yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }
}
