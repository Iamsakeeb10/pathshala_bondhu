import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'app_svg_icon.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// One destination of the [AppBottomNavBar].
///
/// Takes an [IconData] rather than an asset path because the five navigation
/// glyphs have not been exported from Figma yet. Swapping to `AppSvgIcon` is a
/// change to this class and its one usage.
@immutable
class AppBottomNavItem {
  const AppBottomNavItem({
    this.icon,
    this.activeIcon,
    this.assetPath,
    required this.label,
  });

  final IconData? icon;
  final IconData? activeIcon;
  final String? assetPath;
  final String label;
}

/// Presentational five-tab bottom bar. Owns no navigation of its own so it can
/// later be dropped into a `StatefulShellRoute` without changes.
class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<AppBottomNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.ink11)),
      ),
      child: SafeArea(
        top: false,
        // Height follows the content rather than being pinned, so the bar
        // cannot overflow at large text scales or on unusually wide viewports.
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var index = 0; index < items.length; index++)
              Expanded(
                child: _NavTab(
                  item: items[index],
                  selected: index == currentIndex,
                  onTap: () => onTap(index),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final AppBottomNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary1 : AppColors.ink7;

    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 2.h,
            width: 44.w,
            decoration: BoxDecoration(
              color: selected ? AppColors.primary1 : Colors.transparent,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(23.r),
                bottomRight: Radius.circular(23.r),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(0, 6.h, 0, 8.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (item.assetPath != null)
                  AppSvgIcon(
                    asset: item.assetPath!,
                    size: 22.r,
                    color: color,
                  )
                else
                  Icon(
                    selected ? item.activeIcon : item.icon,
                    size: 22.r,
                    color: color,
                  ),
                SizedBox(height: 4.h),
                Flexible(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.captionMd.copyWith(
                      color: color,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
