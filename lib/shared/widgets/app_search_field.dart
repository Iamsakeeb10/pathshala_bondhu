import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../localization/app_localizations.dart';
import '../utils/app_colors.dart';

/// Teachers-style search field: 48 height, 16 radius, hairline, sage shadow.
class AppSearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final VoidCallback? onClear;
  final bool isBusy;
  final FocusNode? focusNode;

  const AppSearchField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onChanged,
    this.onClear,
    this.isBusy = false,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final query = controller.text;
    final l10n = AppLocalizations.of(context);

    return Container(
      height: 48.h,
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.borderOf(context)),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: const Color(0xFF054825).withValues(alpha: 0.04),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
        ],
      ),
      padding: EdgeInsets.only(
        left: 16.w,
        right: query.isNotEmpty || isBusy ? 4.w : 16.w,
      ),
      alignment: Alignment.center,
      child: Row(
        children: [
          Icon(Icons.search_rounded, color: AppColors.primaryDark, size: 20.sp),
          SizedBox(width: 8.w),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              textAlignVertical: TextAlignVertical.center,
              style: TextStyle(
                fontSize: 14.sp,
                height: 1,
                color: AppColors.inkOf(context),
              ),
              decoration: InputDecoration(
                isDense: true,
                hintText: hintText,
                hintStyle: TextStyle(
                  fontSize: 14.sp,
                  height: 1,
                  color: AppColors.mutedOf(context),
                ),
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (isBusy)
            Padding(
              padding: EdgeInsets.only(right: 8.w),
              child: SizedBox(
                width: 20.w,
                height: 20.w,
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              ),
            )
          else if (query.isNotEmpty)
            IconButton(
              tooltip: l10n?.translate('clear_search') ?? 'Clear Search',
              padding: EdgeInsets.zero,
              constraints: BoxConstraints.tightFor(width: 40.w, height: 40.w),
              icon: Icon(
                Icons.clear_rounded,
                color: AppColors.mutedOf(context),
                size: 20.sp,
              ),
              onPressed: () {
                controller.clear();
                onClear?.call();
                onChanged('');
              },
            ),
        ],
      ),
    );
  }
}
