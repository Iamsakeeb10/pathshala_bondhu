import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'app_search_field.dart';

/// Search field that animates open and closed under the AppBar.
class AppCollapsibleSearch extends StatelessWidget {
  final bool visible;
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final FocusNode? focusNode;
  final bool isBusy;
  final EdgeInsetsGeometry? padding;

  const AppCollapsibleSearch({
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
