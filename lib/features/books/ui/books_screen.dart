import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/utils/selected_child.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/child_chip.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/dashboard_widgets.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../students/provider/student_provider.dart';
import '../data/models/books_models.dart';
import '../provider/books_provider.dart';

/// Parent books list for the selected child.
class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  bool _waitingForInitialLoad = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await context.read<BooksProvider>().fetchBookList();
      } finally {
        if (mounted) setState(() => _waitingForInitialLoad = false);
      }
    });
  }

  Future<void> _refresh() {
    return context.read<BooksProvider>().fetchBookList(forceRefresh: true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(
            title: l10n.translate('books'),
            subtitle: selectedChildName(context),
            showBackButton: true,
          ),
          Expanded(
            child: Consumer<BooksProvider>(
              builder: (context, provider, child) {
                return Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
                      child: const ChildChip(),
                    ),
                    Expanded(child: _body(provider, l10n)),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(BooksProvider provider, AppLocalizations l10n) {
    if (!provider.hasData &&
        (_waitingForInitialLoad || provider.isLoading) &&
        provider.errorMessage == null) {
      return LoadingShimmer.alignedList(itemCount: 5, itemHeight: 96);
    }

    if (provider.errorMessage != null && !provider.hasData) {
      return AppRefreshable(
        onRefresh: _refresh,
        child: ErrorState(
          message: provider.errorMessage!,
          onRetry: provider.retry,
        ),
      );
    }

    if (provider.isEmpty) {
      return AppRefreshable(
        onRefresh: _refresh,
        child: EmptyState(
          icon: Icons.book_outlined,
          message: l10n.translate('no_books_found'),
          subMessage: l10n.translate('no_books_assigned'),
        ),
      );
    }

    if (provider.hasData) {
      return Column(
        children: [
          if (provider.isLoading)
            LinearProgressIndicator(
              minHeight: 2.h,
              color: AppColors.primary,
              backgroundColor: AppColors.borderOf(context),
            ),
          Expanded(child: _buildBookList(provider.data!, l10n)),
        ],
      );
    }

    return AppRefreshable(
      onRefresh: _refresh,
      child: EmptyState(
        icon: Icons.book_outlined,
        message: l10n.translate('no_books_found'),
      ),
    );
  }

  Widget _buildBookList(BookListResponse data, AppLocalizations l10n) {
    final studentProvider = context.watch<StudentProvider>();
    final selectedStudent = studentProvider.selectedStudent;

    List<ChildBookList> booksToShow = data.childrenBookLists;
    if (selectedStudent != null) {
      booksToShow = data.childrenBookLists
          .where((b) => b.studentId == selectedStudent.studentId)
          .toList();
    }

    if (booksToShow.isEmpty) {
      return AppRefreshable(
        onRefresh: _refresh,
        child: EmptyState(
          icon: Icons.book_outlined,
          message: l10n.translate('no_child_records'),
        ),
      );
    }

    return AppRefreshable(
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
        children: [
          if (data.schoolName.trim().isNotEmpty) ...[
            Text(
              data.schoolName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.mutedOf(context),
              ),
            ),
            SizedBox(height: 12.h),
          ],
          ...booksToShow.map((child) => _buildStudentBookList(child, l10n)),
        ],
      ),
    );
  }

  Widget _buildStudentBookList(ChildBookList child, AppLocalizations l10n) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: dashboardCardDecoration(context),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 8.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  child.studentName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkOf(context),
                  ),
                ),
                Text(
                  child.classInfo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColors.mutedOf(context),
                  ),
                ),
              ],
            ),
          ),
          if (child.books.isEmpty)
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
              child: Text(
                l10n.translate('no_books_found'),
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.mutedOf(context),
                ),
              ),
            )
          else
            ...List.generate(child.books.length, (index) {
              return _buildBookRow(child.books[index], index + 1, l10n);
            }),
          Padding(
            padding: EdgeInsets.all(12.w),
            child: Text(
              '${l10n.translate('total_books')}: ${child.books.length}',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookRow(BookInfo book, int serialNo, AppLocalizations l10n) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.borderOf(context))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 28.w,
            child: Text(
              '$serialNo',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        book.bookName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.inkOf(context),
                        ),
                      ),
                    ),
                    if (book.mandatory)
                      Container(
                        margin: EdgeInsets.only(left: 8.w),
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Text(
                          l10n.translate('mandatory'),
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.error,
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 6.h),
                _detail(l10n.translate('subject'), book.subject),
                _detail(l10n.translate('author'), book.author),
                _detail(l10n.translate('publisher'), book.publisher),
                _detail(l10n.translate('edition'), book.edition),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detail(String label, String value) {
    if (value.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(bottom: 2.h),
      child: Text(
        '$label: $value',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 13.sp, color: AppColors.mutedOf(context)),
      ),
    );
  }
}
