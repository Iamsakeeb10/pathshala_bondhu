import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_filter_chip.dart';
import '../../../../shared/widgets/app_search_field.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_appbar.dart';

bool _adminBottomSheetOpen = false;

/// Runs [open] unless an admin bottom sheet is already opening or open.
///
/// A repeated tap while the first sheet is still being prepared otherwise
/// stacks a second sheet on top of it.
Future<T?> guardAdminBottomSheet<T>(Future<T?> Function() open) async {
  if (_adminBottomSheetOpen) return null;
  _adminBottomSheetOpen = true;
  try {
    return await open();
  } finally {
    _adminBottomSheetOpen = false;
  }
}

Future<T?> showAdminFilterSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  return guardAdminBottomSheet(
    () => showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceOf(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: builder,
    ),
  );
}

/// Shows a bottom sheet immediately and fills it once [load] completes.
///
/// [initialData] is shown while loading, which lets detail sheets display
/// the item already visible in the list.
class AdminAsyncSheet<T> extends StatefulWidget {
  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data) builder;
  final T? initialData;
  final void Function(Object error)? onError;
  final bool Function(T data)? closeWhen;
  final VoidCallback? onCloseWhen;
  final bool closeOnError;

  const AdminAsyncSheet({
    super.key,
    required this.load,
    required this.builder,
    this.initialData,
    this.onError,
    this.closeWhen,
    this.onCloseWhen,
    this.closeOnError = false,
  });

  @override
  State<AdminAsyncSheet<T>> createState() => _AdminAsyncSheetState<T>();
}

class _AdminAsyncSheetState<T> extends State<AdminAsyncSheet<T>> {
  T? _data;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _data = widget.initialData;
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await widget.load();
      if (!mounted) return;
      if (widget.closeWhen?.call(data) ?? false) {
        _close();
        widget.onCloseWhen?.call();
        return;
      }
      setState(() {
        _data = data;
        _loaded = true;
      });
    } catch (error) {
      if (!mounted) return;
      if (widget.closeOnError) {
        _close();
        widget.onError?.call(error);
        return;
      }
      setState(() => _loaded = true);
    }
  }

  void _close() {
    final route = ModalRoute.of(context);
    if (route == null || !route.isActive) return;
    if (route.isCurrent) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).removeRoute(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    if (data != null && (_loaded || widget.initialData != null)) {
      return widget.builder(context, data);
    }
    return const SafeArea(
      child: SizedBox(
        height: 180,
        child: Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class AdminFilterButton extends StatelessWidget {
  final VoidCallback onTap;
  final String tooltip;
  final bool active;

  const AdminFilterButton({
    super.key,
    required this.onTap,
    required this.tooltip,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    final button = AppBarCircleButton(
      icon: Icons.tune_rounded,
      tooltip: tooltip,
      onTap: onTap,
    );
    if (!active) return button;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        button,
        Positioned(
          right: 3.w,
          top: 3.w,
          child: Container(
            width: 9.w,
            height: 9.w,
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
              border: Border.all(
                color: Theme.of(context).scaffoldBackgroundColor,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class AdminCollapsibleSearch extends StatelessWidget {
  final bool visible;
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final FocusNode? focusNode;
  final bool isBusy;
  final EdgeInsetsGeometry? padding;

  const AdminCollapsibleSearch({
    super.key,
    required this.visible,
    required this.controller,
    required this.hintText,
    required this.onChanged,
    this.focusNode,
    this.isBusy = false,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: !visible
          ? const SizedBox(width: double.infinity, height: 0)
          : Padding(
              padding: padding ?? EdgeInsets.fromLTRB(16.w, 2.h, 16.w, 8.h),
              child: AppSearchField(
                controller: controller,
                focusNode: focusNode,
                hintText: hintText,
                onChanged: onChanged,
                isBusy: isBusy,
              ),
            ),
    );
  }
}

class AdminCircularFab extends StatelessWidget {
  final String tooltip;
  final VoidCallback onPressed;
  final IconData icon;

  const AdminCircularFab({
    super.key,
    required this.tooltip,
    required this.onPressed,
    this.icon = Icons.add_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      // Admin tabs stay mounted together in an IndexedStack, so the default
      // shared hero tag would put duplicate heroes in one subtree.
      heroTag: null,
      tooltip: tooltip,
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.onPrimary,
      shape: const CircleBorder(),
      onPressed: onPressed,
      child: Icon(icon, size: 26.sp),
    );
  }
}

class AdminFilterSectionLabel extends StatelessWidget {
  final String label;

  const AdminFilterSectionLabel(this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 12.sp,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
        color: AppColors.mutedOf(context),
      ),
    );
  }
}

class AdminFilterSheetFrame extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final VoidCallback? onClear;
  final VoidCallback onApply;
  final String? subtitle;

  const AdminFilterSheetFrame({
    super.key,
    required this.title,
    required this.children,
    required this.onApply,
    this.onClear,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final viewInsets = MediaQuery.of(context).viewInsets.bottom;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 20.h + viewInsets),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppColors.borderOf(context),
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Container(
                    width: 36.w,
                    height: 36.w,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(
                      Icons.tune_rounded,
                      size: 18.sp,
                      color: AppColors.primary,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.inkOf(context),
                          ),
                        ),
                        if (subtitle != null && subtitle!.trim().isNotEmpty)
                          Text(
                            subtitle!,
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
                  IconButton(
                    tooltip: l10n.translate('close'),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.close_rounded,
                      size: 20.sp,
                      color: AppColors.mutedOf(context),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              ...children,
              SizedBox(height: 22.h),
              if (onClear != null) ...[
                CustomButton(
                  text: l10n.translate('admin_clear_filters'),
                  isOutlined: true,
                  height: 48.h,
                  onPressed: onClear!,
                ),
                SizedBox(height: 10.h),
              ],
              CustomButton(
                text: l10n.translate('admin_apply_filters'),
                height: 48.h,
                onPressed: onApply,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AdminFilterChipWrap extends StatelessWidget {
  final List<Widget> children;

  const AdminFilterChipWrap({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Wrap(spacing: 8.w, runSpacing: 8.h, children: children);
  }
}

class AdminFilterChipOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const AdminFilterChipOption({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppFilterChip(label: label, selected: selected, onTap: onTap);
  }
}
