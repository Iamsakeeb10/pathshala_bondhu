import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import 'app_svg_icon.dart';

/// White app bar used by Employee Directory and related pushed screens:
/// optional back/close + centered title + optional filter / search / create.
///
/// When none of [onFilter], [onSearch], or [onCreate] are set, trailing
/// actions are omitted (e.g. Admin Settings).
///
/// Prefer [onClose] for modal-style screens (X icon); [onBack] for the
/// chevron. If both are set, [onClose] wins.
class EmployeeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const EmployeeAppBar({
    super.key,
    required this.title,
    this.hasActiveFilter = false,
    this.onFilter,
    this.onSearch,
    this.onCreate,
    this.onBack,
    this.onClose,
    this.backSemanticsLabel,
    this.closeSemanticsLabel,
    this.filterSemanticsLabel,
    this.searchSemanticsLabel,
    this.createSemanticsLabel,
    this.backgroundColor,
    this.showBottomDivider = true,
  });

  final String title;
  final bool hasActiveFilter;
  final VoidCallback? onFilter;
  final VoidCallback? onSearch;

  /// When set, shows the create action (Employee tab). Directory omits it.
  final VoidCallback? onCreate;

  /// When set, shows a leading back chevron (Directory / pushed screens).
  final VoidCallback? onBack;

  /// When set, shows a leading close (X) instead of the back chevron.
  final VoidCallback? onClose;
  final String? backSemanticsLabel;
  final String? closeSemanticsLabel;
  final String? filterSemanticsLabel;
  final String? searchSemanticsLabel;
  final String? createSemanticsLabel;

  /// Defaults to white. Pass the page body color (e.g. More tab) to blend.
  final Color? backgroundColor;

  /// When false, omits the bottom hairline (e.g. when bar matches body bg).
  final bool showBottomDivider;

  static const double _height = 56;

  bool get _hasActions =>
      onFilter != null || onSearch != null || onCreate != null;

  @override
  Size get preferredSize =>
      Size.fromHeight(_height.h + (showBottomDivider ? 1 : 0));

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? Colors.white;

    return AppBar(
      backgroundColor: bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      centerTitle: true,
      toolbarHeight: _height.h,
      automaticallyImplyLeading: false,
      leading: onClose != null
          ? IconButton(
              onPressed: onClose,
              tooltip: closeSemanticsLabel,
              icon: AppSvgIcon(
                asset: AppAssets.close,
                size: 24.w,
                color: AppColors.ink1,
                semanticsLabel: closeSemanticsLabel,
              ),
            )
          : onBack == null
          ? null
          : IconButton(
              onPressed: onBack,
              tooltip: backSemanticsLabel,
              icon: AppSvgIcon(
                asset: AppAssets.searchBack,
                size: 24.w,
                color: AppColors.ink1,
                semanticsLabel: backSemanticsLabel,
              ),
            ),
      title: Text(
        title,
        style: AppTypography.subtitleSmSemiBold.copyWith(color: AppColors.ink1),
      ),
      bottom: showBottomDivider
          ? PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Divider(height: 3, thickness: 3, color: AppColors.ink11),
            )
          : null,
      actions: [
        if (onFilter != null)
          IconButton(
            onPressed: onFilter,
            tooltip: filterSemanticsLabel,
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                AppSvgIcon(
                  asset: AppAssets.filter,
                  size: 24.w,
                  color: AppColors.ink2,
                  semanticsLabel: filterSemanticsLabel,
                ),
                if (hasActiveFilter)
                  Positioned(
                    top: -3.h,
                    right: 0.w,
                    child: Container(
                      width: 13.w,
                      height: 13.w,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Container(
                        width: 8.w,
                        height: 8.w,
                        decoration: const BoxDecoration(
                          color: AppColors.secondary1,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        if (onSearch != null)
          IconButton(
            onPressed: onSearch,
            tooltip: searchSemanticsLabel,
            icon: AppSvgIcon(
              asset: AppAssets.search,
              size: 24.w,
              color: AppColors.ink1,
              semanticsLabel: searchSemanticsLabel,
            ),
          ),
        if (onCreate != null)
          IconButton(
            onPressed: onCreate,
            tooltip: createSemanticsLabel,
            icon: AppSvgIcon(
              asset: AppAssets.create,
              size: 24.w,
              color: AppColors.ink2,
              semanticsLabel: createSemanticsLabel,
            ),
          ),
        if (_hasActions) SizedBox(width: 4.w),
      ],
    );
  }
}
