import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../app/theme/app_radius.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../models/admin_session.dart';
import '../../utils/admin_drawer_menu.dart';
import '../../utils/admin_navigation.dart';
import '../../utils/admin_role_label.dart';

/// Side navigation for admin modules, with expandable nested groups.
class AdminNavigationDrawer extends StatefulWidget {
  final AdminSession session;
  final List<AdminDrawerNode> nodes;
  final String? expandedGroupId;
  final AdminHomeDestination? currentDestination;
  final bool homeSelected;
  final bool profileSelected;
  final String currentTab;
  final ValueChanged<String?> onExpandedGroupChanged;
  final ValueChanged<AdminHomeDestination> onOpenDestination;
  final VoidCallback onOpenHome;
  final VoidCallback onClose;
  final VoidCallback onLogout;

  const AdminNavigationDrawer({
    super.key,
    required this.session,
    required this.nodes,
    required this.expandedGroupId,
    required this.currentDestination,
    required this.homeSelected,
    required this.profileSelected,
    required this.currentTab,
    required this.onExpandedGroupChanged,
    required this.onOpenDestination,
    required this.onOpenHome,
    required this.onClose,
    required this.onLogout,
  });

  @override
  State<AdminNavigationDrawer> createState() => _AdminNavigationDrawerState();
}

class _AdminNavigationDrawerState extends State<AdminNavigationDrawer> {
  final Set<String> _expandedNested = <String>{};

  String _label(AppLocalizations l10n, AdminDrawerNode node) {
    final key = node.labelKey;
    if (key != null && (node.destination != null || node.group != null)) {
      return l10n.translate(key);
    }
    final label = node.label?.trim();
    if (label != null && label.isNotEmpty) return label;
    if (key != null) return l10n.translate(key);
    return l10n.translate('not_available');
  }

  bool _selected(AdminDrawerNode node) {
    final current =
        widget.currentDestination ??
        switch (widget.currentTab) {
          'students' => AdminHomeDestination.students,
          'fees' => AdminHomeDestination.monthlyFees,
          _ => null,
        };
    if (current == null || node.destination == null) return false;
    if (node.destination == current) return true;
    if (node.destination == AdminHomeDestination.attendance &&
        (current == AdminHomeDestination.studentAttendance ||
            current == AdminHomeDestination.teacherAttendance)) {
      return true;
    }
    return false;
  }

  void _open(AdminHomeDestination destination) {
    widget.onClose();
    widget.onOpenDestination(destination);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final width = MediaQuery.sizeOf(context).width;
    final drawerWidth = width < 360
        ? width * 0.86
        : (width * 0.82).clamp(280.0, 340.0);

    return Drawer(
      width: drawerWidth,
      backgroundColor: AppColors.pageOf(context),
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _header(context, l10n),
            Divider(height: 1, color: AppColors.borderOf(context)),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 12.h),
                children: [
                  _row(
                    context,
                    icon: Icons.home_outlined,
                    label: l10n.translate('home'),
                    selected: widget.homeSelected,
                    onTap: () {
                      widget.onClose();
                      widget.onOpenHome();
                    },
                  ),
                  SizedBox(height: 4.h),
                  if (widget.nodes.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 20.h,
                      ),
                      child: Text(
                        l10n.translate('admin_drawer_empty'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: AppColors.mutedOf(context),
                        ),
                      ),
                    ),
                  for (final node in widget.nodes)
                    Padding(
                      padding: EdgeInsets.only(bottom: 8.h),
                      child: node.isExpandable
                          ? Container(
                              decoration: BoxDecoration(
                                color: AppColors.surfaceOf(context),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.xl,
                                ),
                                border: Border.all(
                                  color: AppColors.borderOf(context),
                                ),
                              ),
                              padding: EdgeInsets.symmetric(
                                horizontal: 4.w,
                                vertical: 4.h,
                              ),
                              child: _node(
                                context,
                                l10n,
                                node,
                                depth: 0,
                                topLevel: true,
                              ),
                            )
                          : _node(
                              context,
                              l10n,
                              node,
                              depth: 0,
                              topLevel: true,
                            ),
                    ),
                ],
              ),
            ),
            Divider(height: 1, color: AppColors.borderOf(context)),
            Padding(
              padding: EdgeInsets.fromLTRB(12.w, 6.h, 12.w, 8.h),
              child: Column(
                children: [
                  _row(
                    context,
                    icon: Icons.person_outline,
                    label: l10n.translate('profile'),
                    selected: widget.profileSelected,
                    onTap: () => _open(AdminHomeDestination.profile),
                  ),
                  _row(
                    context,
                    icon: Icons.logout_rounded,
                    label: l10n.translate('logout'),
                    iconColor: AppColors.error,
                    onTap: widget.onLogout,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context, AppLocalizations l10n) {
    final schoolName = widget.session.school.name.trim();
    final userName = widget.session.user.name.trim();
    final logoUrl = widget.session.school.logoUrl?.trim();
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 14.h),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: logoUrl != null && logoUrl.isNotEmpty
                ? Image.network(
                    logoUrl,
                    width: 44.w,
                    height: 44.w,
                    fit: BoxFit.cover,
                    errorBuilder: (context, _, __) => _logoFallback(),
                  )
                : _logoFallback(),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  schoolName.isEmpty
                      ? l10n.translate('admin_panel')
                      : schoolName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.inkOf(context),
                  ),
                ),
                if (userName.isNotEmpty) ...[
                  SizedBox(height: 2.h),
                  Text(
                    userName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: AppColors.inkOf(context),
                    ),
                  ),
                ],
                Text(
                  adminRoleLabel(l10n, widget.session),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.mutedOf(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _logoFallback() {
    return Container(
      width: 44.w,
      height: 44.w,
      color: Theme.of(context).brightness == Brightness.dark
          ? AppColors.borderDark
          : AppColors.lightSage,
      child: Icon(Icons.school_outlined, size: 22.sp, color: AppColors.primary),
    );
  }

  Widget _node(
    BuildContext context,
    AppLocalizations l10n,
    AdminDrawerNode node, {
    required int depth,
    required bool topLevel,
  }) {
    final label = _label(l10n, node);
    if (!node.isExpandable) {
      final destination = node.destination;
      return _row(
        context,
        icon: node.icon,
        label: label,
        depth: depth,
        selected: _selected(node),
        onTap: destination == null ? null : () => _open(destination),
      );
    }

    final expanded = topLevel
        ? widget.expandedGroupId == node.id
        : _expandedNested.contains(node.id);
    void toggle() {
      if (topLevel) {
        widget.onExpandedGroupChanged(expanded ? null : node.id);
      } else {
        setState(() {
          if (expanded) {
            _expandedNested.remove(node.id);
          } else {
            _expandedNested.add(node.id);
          }
        });
      }
    }

    final destination = node.destination;
    final containsCurrent = node.containsDestination(widget.currentDestination);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _row(
          context,
          icon: node.icon,
          label: label,
          depth: depth,
          selected: _selected(node) || (!expanded && containsCurrent),
          emphasized:
              node.group != null && topLevel && node.destination == null,
          onTap: destination != null ? () => _open(destination) : toggle,
          trailing: Semantics(
            button: true,
            label: expanded
                ? l10n.translate('admin_drawer_collapse')
                : l10n.translate('admin_drawer_expand'),
            child: InkWell(
              onTap: toggle,
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: SizedBox(
                width: 48.w,
                height: 48.h,
                child: Icon(
                  expanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: AppColors.mutedOf(context),
                  size: 22.sp,
                ),
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 180),
          alignment: Alignment.topCenter,
          curve: Curves.easeOut,
          child: expanded
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < node.children.length; i++)
                      _connectedChild(
                        context,
                        depth: depth,
                        isLast: i == node.children.length - 1,
                        child: _node(
                          context,
                          l10n,
                          node.children[i],
                          depth: depth + 1,
                          topLevel: false,
                        ),
                      ),
                  ],
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }

  Widget _connectedChild(
    BuildContext context, {
    required int depth,
    required bool isLast,
    required Widget child,
  }) {
    final lineStart = 20.w + depth * 16.w;
    return CustomPaint(
      painter: _TreeConnectorPainter(
        color: AppColors.borderOf(context),
        lineStart: lineStart,
        branchLength: 5.w,
        isLast: isLast,
        textDirection: Directionality.of(context),
      ),
      child: child,
    );
  }

  Widget _row(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback? onTap,
    int depth = 0,
    bool selected = false,
    bool emphasized = false,
    Widget? trailing,
    Color? iconColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final start = 10.w + depth * 16.w;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: Material(
        color: selected
            ? (isDark ? AppColors.borderDark : AppColors.lightSage)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: 48.h),
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: start,
                end: trailing == null ? 10.w : 0,
                top: 6.h,
                bottom: 6.h,
              ),
              child: Row(
                children: [
                  Icon(
                    icon,
                    size: depth == 0 ? 21.sp : 18.sp,
                    color:
                        iconColor ??
                        (selected
                            ? AppColors.primary
                            : AppColors.mutedOf(context)),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: depth == 0 ? 15.sp : 14.sp,
                        fontWeight: selected || emphasized
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: iconColor ?? AppColors.inkOf(context),
                        height: 1.25,
                      ),
                    ),
                  ),
                  if (trailing != null) trailing,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Vertical guide and curved branch that connect a nested drawer item to its parent.
class _TreeConnectorPainter extends CustomPainter {
  final Color color;
  final double lineStart;
  final double branchLength;
  final bool isLast;
  final TextDirection textDirection;

  const _TreeConnectorPainter({
    required this.color,
    required this.lineStart,
    required this.branchLength,
    required this.isLast,
    required this.textDirection,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final rtl = textDirection == TextDirection.rtl;
    final x = rtl ? size.width - lineStart : lineStart;
    final middle = size.height / 2;
    final direction = rtl ? -1.0 : 1.0;
    final radius = 5.0;

    final verticalEnd = isLast ? middle - radius : size.height;
    canvas.drawLine(Offset(x, 0), Offset(x, verticalEnd), paint);

    final path = Path()
      ..moveTo(x, middle - radius)
      ..quadraticBezierTo(x, middle, x + direction * radius, middle)
      ..lineTo(x + direction * branchLength, middle);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TreeConnectorPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.lineStart != lineStart ||
        oldDelegate.branchLength != branchLength ||
        oldDelegate.isLast != isLast ||
        oldDelegate.textDirection != textDirection;
  }
}
