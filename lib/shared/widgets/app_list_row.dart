import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../app/theme/app_radius.dart';
import '../utils/app_colors.dart';

/// Rounded list group whose fill and ripple stay inside the border.
class AppGroupedCard extends StatelessWidget {
  final List<Widget> children;

  const AppGroupedCard({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(AppRadius.xl),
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
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              children[i],
              if (i != children.length - 1)
                Divider(height: 1, color: AppColors.borderOf(context)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Labeled row used on home and settings lists.
class AppListRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Color? iconColor;

  /// Places [trailing] on the title line so the title and trailing widget
  /// share the same vertical center, with [subtitle] below that line.
  final bool alignTrailingWithTitle;

  const AppListRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
    this.iconColor,
    this.alignTrailingWithTitle = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final leading = Container(
      width: 40.w,
      height: 40.w,
      decoration: BoxDecoration(
        color: isDark ? AppColors.borderDark : AppColors.lightSage,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Icon(icon, size: 22.sp, color: iconColor ?? AppColors.primary),
    );
    final titleText = Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.w600,
        color: AppColors.inkOf(context),
      ),
    );
    final hasSubtitle = subtitle != null && subtitle!.trim().isNotEmpty;
    final subtitleText = Text(
      subtitle ?? '',
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: 13.sp, color: AppColors.mutedOf(context)),
    );
    final trailingWidget =
        trailing ??
        Icon(Icons.chevron_right_rounded, color: AppColors.mutedOf(context));

    final Widget content;
    if (alignTrailingWithTitle) {
      content = _TitleAlignedRow(
        spacing: 12.w,
        subtitleSpacing: 2.h,
        hasSubtitle: hasSubtitle,
        textDirection: Directionality.of(context),
        leading: leading,
        title: titleText,
        trailing: trailingWidget,
        subtitle: subtitleText,
      );
    } else {
      content = Row(
        children: [
          leading,
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                titleText,
                if (subtitle != null) ...[SizedBox(height: 2.h), subtitleText],
              ],
            ),
          ),
          trailingWidget,
        ],
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          child: content,
        ),
      ),
    );
  }
}

class AppSectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const AppSectionHeader({super.key, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(0, 8.h, 0, 8.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.mutedOf(context),
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class AppStatusChip extends StatelessWidget {
  final String label;
  final bool positive;

  const AppStatusChip({super.key, required this.label, required this.positive});

  @override
  Widget build(BuildContext context) {
    final color = positive ? AppColors.primary : AppColors.error;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

/// Lays out the leading icon, title, and trailing widget on one vertically
/// centered line, and places the subtitle directly beneath the title.
class _TitleAlignedRow extends MultiChildRenderObjectWidget {
  final double spacing;
  final double subtitleSpacing;
  final bool hasSubtitle;
  final TextDirection textDirection;

  _TitleAlignedRow({
    required this.spacing,
    required this.subtitleSpacing,
    required this.hasSubtitle,
    required this.textDirection,
    required Widget leading,
    required Widget title,
    required Widget trailing,
    required Widget subtitle,
  }) : super(children: [leading, title, trailing, if (hasSubtitle) subtitle]);

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderTitleAlignedRow(
      spacing: spacing,
      subtitleSpacing: subtitleSpacing,
      hasSubtitle: hasSubtitle,
      textDirection: textDirection,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderTitleAlignedRow renderObject,
  ) {
    renderObject
      ..spacing = spacing
      ..subtitleSpacing = subtitleSpacing
      ..hasSubtitle = hasSubtitle
      ..textDirection = textDirection;
  }
}

class _RenderTitleAlignedRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TitleAlignedParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TitleAlignedParentData> {
  _RenderTitleAlignedRow({
    required double spacing,
    required double subtitleSpacing,
    required bool hasSubtitle,
    required TextDirection textDirection,
  }) : _spacing = spacing,
       _subtitleSpacing = subtitleSpacing,
       _hasSubtitle = hasSubtitle,
       _textDirection = textDirection;

  double _spacing;
  double get spacing => _spacing;
  set spacing(double value) {
    if (_spacing == value) return;
    _spacing = value;
    markNeedsLayout();
  }

  double _subtitleSpacing;
  double get subtitleSpacing => _subtitleSpacing;
  set subtitleSpacing(double value) {
    if (_subtitleSpacing == value) return;
    _subtitleSpacing = value;
    markNeedsLayout();
  }

  bool _hasSubtitle;
  bool get hasSubtitle => _hasSubtitle;
  set hasSubtitle(bool value) {
    if (_hasSubtitle == value) return;
    _hasSubtitle = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  TextDirection get textDirection => _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  List<RenderBox> get _children {
    final children = <RenderBox>[];
    var child = firstChild;
    while (child != null) {
      children.add(child);
      child = childAfter(child);
    }
    return children;
  }

  Offset _childOffset(RenderBox child) {
    return (child.parentData! as _TitleAlignedParentData).offset;
  }

  void _setChildOffset(RenderBox child, Offset offset) {
    (child.parentData! as _TitleAlignedParentData).offset = offset;
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TitleAlignedParentData) {
      child.parentData = _TitleAlignedParentData();
    }
  }

  @override
  void performLayout() {
    final children = _children;
    final leading = children[0];
    final title = children[1];
    final trailing = children[2];
    final subtitle = _hasSubtitle && children.length > 3 ? children[3] : null;

    final loose = constraints.loosen();
    leading.layout(loose, parentUsesSize: true);
    trailing.layout(loose, parentUsesSize: true);

    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : constraints.constrainWidth(
            leading.size.width +
                _spacing +
                trailing.size.width +
                title.getMaxIntrinsicWidth(double.infinity),
          );
    final textWidth = math.max(
      0.0,
      width - leading.size.width - _spacing - trailing.size.width,
    );
    final textConstraints = BoxConstraints(maxWidth: textWidth);
    title.layout(textConstraints, parentUsesSize: true);
    subtitle?.layout(textConstraints, parentUsesSize: true);

    final lineHeight = math.max(
      title.size.height,
      math.max(leading.size.height, trailing.size.height),
    );
    final titleTop = (lineHeight - title.size.height) / 2;
    final rtl = _textDirection == TextDirection.rtl;
    final textLeft = rtl ? trailing.size.width : leading.size.width + _spacing;

    _setChildOffset(
      leading,
      Offset(
        rtl ? width - leading.size.width : 0,
        (lineHeight - leading.size.height) / 2,
      ),
    );
    _setChildOffset(title, Offset(textLeft, titleTop));
    _setChildOffset(
      trailing,
      Offset(
        rtl ? 0 : width - trailing.size.width,
        (lineHeight - trailing.size.height) / 2,
      ),
    );

    var height = lineHeight;
    if (subtitle != null) {
      final subtitleTop = titleTop + title.size.height + _subtitleSpacing;
      final subtitleLeft = rtl
          ? textLeft + textWidth - subtitle.size.width
          : textLeft;
      _setChildOffset(subtitle, Offset(subtitleLeft, subtitleTop));
      height = math.max(height, subtitleTop + subtitle.size.height);
    }

    size = constraints.constrain(Size(width, height));
  }

  double _intrinsicHeight(double width) {
    final children = _children;
    if (children.length < 3) return 0;
    final leading = children[0];
    final title = children[1];
    final trailing = children[2];
    final subtitle = _hasSubtitle && children.length > 3 ? children[3] : null;
    final textWidth = math.max(
      0.0,
      width -
          leading.getMaxIntrinsicWidth(double.infinity) -
          _spacing -
          trailing.getMaxIntrinsicWidth(double.infinity),
    );
    final lineHeight = math.max(
      title.getMaxIntrinsicHeight(textWidth),
      math.max(
        leading.getMaxIntrinsicHeight(double.infinity),
        trailing.getMaxIntrinsicHeight(double.infinity),
      ),
    );
    if (subtitle == null) return lineHeight;
    final titleHeight = title.getMaxIntrinsicHeight(textWidth);
    final subtitleTop =
        (lineHeight - titleHeight) / 2 + titleHeight + _subtitleSpacing;
    return math.max(
      lineHeight,
      subtitleTop + subtitle.getMaxIntrinsicHeight(textWidth),
    );
  }

  @override
  double computeMinIntrinsicHeight(double width) => _intrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _intrinsicHeight(width);

  @override
  double computeMinIntrinsicWidth(double height) {
    final children = _children;
    if (children.length < 3) return 0;
    return children[0].getMinIntrinsicWidth(height) +
        _spacing +
        children[1].getMinIntrinsicWidth(height) +
        children[2].getMinIntrinsicWidth(height);
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    final children = _children;
    if (children.length < 3) return 0;
    return children[0].getMaxIntrinsicWidth(height) +
        _spacing +
        children[1].getMaxIntrinsicWidth(height) +
        children[2].getMaxIntrinsicWidth(height);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    defaultPaint(context, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return defaultHitTestChildren(result, position: position);
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final children = _children;
    if (children.length < 2) return null;
    final title = children[1];
    final distance = title.getDistanceToActualBaseline(baseline);
    if (distance == null) return null;
    return distance + _childOffset(title).dy;
  }
}

class _TitleAlignedParentData extends ContainerBoxParentData<RenderBox> {}
