import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/child_chip.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../../shared/widgets/custom_appbar.dart';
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
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BooksProvider>().fetchBookList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(title: l10n.translate('books'), showBackButton: true),
          Expanded(
            child: Consumer<BooksProvider>(
              builder: (context, provider, child) {
                return Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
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
    if (provider.isLoading) {
      return Padding(
        padding: EdgeInsets.all(16.w),
        child: LoadingShimmer.list(itemCount: 5, itemHeight: 96),
      );
    }

    if (provider.errorMessage != null) {
      return ErrorState(
        message: provider.errorMessage!,
        onRetry: provider.retry,
      );
    }

    if (provider.isEmpty) {
      return RefreshIndicator(
        onRefresh: () async {
          await provider.fetchBookList();
        },
        color: AppColors.primary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: EmptyState(
              icon: Icons.book_outlined,
              message: l10n.translate('no_books_found'),
              subMessage: l10n.translate('no_books_assigned'),
            ),
          ),
        ),
      );
    }

    if (provider.hasData) {
      return _buildBookList(provider.data!, l10n);
    }

    return const SizedBox.shrink();
  }

  Widget _buildBookList(BookListResponse data, AppLocalizations l10n) {
    final studentProvider = context.watch<StudentProvider>();
    final selectedStudent = studentProvider.selectedStudent;

    List<ChildBookList> booksToShow = data.childrenBookLists;
    if (selectedStudent != null) {
      final filtered = data.childrenBookLists
          .where((b) => b.studentId == selectedStudent.studentId)
          .toList();
      if (filtered.isNotEmpty) {
        booksToShow = filtered;
      }
    }

    return RefreshIndicator(
      onRefresh: () async {
        await context.read<BooksProvider>().fetchBookList();
      },
      color: AppColors.primary,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
        children: [
          Text(
            data.schoolName,
            style: TextStyle(
              fontSize: 14.sp,
              color: AppColors.mutedOf(context),
            ),
          ),
          SizedBox(height: 12.h),
          ...booksToShow.map((child) => _buildStudentBookList(child, l10n)),
        ],
      ),
    );
  }

  Widget _buildStudentBookList(ChildBookList child, AppLocalizations l10n) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.borderDark
              : AppColors.border,
        ),
      ),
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
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkOf(context),
                  ),
                ),
                Text(
                  child.classInfo,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColors.mutedOf(context),
                  ),
                ),
              ],
            ),
          ),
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
        border: Border(
          top: BorderSide(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.borderDark
                : AppColors.border,
          ),
        ),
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
    return Padding(
      padding: EdgeInsets.only(bottom: 2.h),
      child: Text(
        '$label: $value',
        style: TextStyle(
          fontSize: 13.sp,
          color: AppColors.mutedOf(context),
        ),
      ),
    );
  }
}
