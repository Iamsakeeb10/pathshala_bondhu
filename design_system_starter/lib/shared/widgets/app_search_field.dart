import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_typography.dart';

/// Pill-shaped search input matching the Brickbox Figma search header.
///
/// Distinct from [AppTextField], which uses the outlined floating-label pattern
/// for auth forms.
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    required this.hintText,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.suffix,
    this.autofocus = false,
    this.enabled = true,
  });

  final String hintText;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? suffix;
  final bool autofocus;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36.h,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        enabled: enabled,
        autofocus: autofocus,
        textInputAction: TextInputAction.go,
        textCapitalization: TextCapitalization.words,
        keyboardType: TextInputType.text,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        style: AppTypography.callout.copyWith(
          color: AppColors.ink1,
          fontWeight: FontWeight.w400,
        ),
        cursorColor: AppColors.primary1,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: AppTypography.callout.copyWith(
            color: AppColors.ink7,
            fontWeight: FontWeight.w400,
          ),
          filled: true,
          fillColor: AppColors.gray50,
          isDense: true,
          contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          suffixIcon: suffix,
          suffixIconConstraints: suffix != null
              ? BoxConstraints(minWidth: 36.w, minHeight: 36.h)
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            borderSide: BorderSide.none,
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}
