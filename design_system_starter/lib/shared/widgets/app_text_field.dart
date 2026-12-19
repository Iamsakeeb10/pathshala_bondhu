import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import 'app_error_message.dart';

/// Outlined text field with a floating label chip that notches the top border,
/// matching the Brickbox Figma input pattern.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.focusNode,
    this.hintText,
    this.errorText,
    this.enabled = true,
    this.readOnly = false,
    this.isRequired = false,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.suffix,
    this.prefix,
    this.suffixIconConstraints,
    this.prefixIconConstraints,
    this.enabledBorderColor,
    this.focusedBorderColor,
    this.focusedBorderWidth = 1,
    this.labelColor,
    this.labelBackgroundColor,
    this.fillColor,
    this.valueColor,
    this.minLines,
    this.maxLines = 1,
    this.alignLabelWithHint = false,
    this.hintMaxLines,
    this.hintStyle,
    this.contentPadding,
  });

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hintText;
  final String? errorText;
  final bool enabled;
  final bool readOnly;

  /// When true, appends a red asterisk to the floating label.
  final bool isRequired;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final Widget? suffix;
  final Widget? prefix;
  /// Defaults to a 36×36 touch target when [suffix] is set.
  final BoxConstraints? suffixIconConstraints;
  /// Defaults to a 36×36 touch target when [prefix] is set.
  final BoxConstraints? prefixIconConstraints;
  final Color? enabledBorderColor;
  final Color? focusedBorderColor;
  final double focusedBorderWidth;
  final Color? labelColor;
  /// Notch behind the floating label. Defaults to [AppColors.surface].
  final Color? labelBackgroundColor;
  /// Field fill. Defaults to [AppColors.surface].
  final Color? fillColor;
  final Color? valueColor;

  /// When set with [maxLines] > 1, enables a multiline textarea.
  final int? minLines;
  final int? maxLines;

  /// Aligns the floating label with the hint for multiline fields.
  final bool alignLabelWithHint;

  /// Caps hint lines independently of [maxLines] (multiline fields otherwise
  /// wrap the hint). Defaults to `1` when [maxLines] is greater than 1.
  final int? hintMaxLines;

  /// Overrides the default ink7 callout hint style.
  final TextStyle? hintStyle;

  /// Overrides the default field content padding.
  final EdgeInsetsGeometry? contentPadding;

  bool get _hasError => errorText != null && errorText!.isNotEmpty;

  TextStyle get _labelTextStyle => AppTypography.calloutSm.copyWith(
    color: labelColor ?? AppColors.ink4,
    fontWeight: FontWeight.w600,
    backgroundColor: labelBackgroundColor ?? AppColors.surface,
    fontSize: 18.sp,
  );

  Widget get _labelWidget {
    if (!isRequired) {
      return Text(label, style: _labelTextStyle);
    }
    return Text.rich(
      TextSpan(
        text: label,
        style: _labelTextStyle,
        children: [
          TextSpan(
            text: '*',
            style: _labelTextStyle.copyWith(color: AppColors.error1),
          ),
        ],
      ),
    );
  }

  InputBorder _outlineBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.r),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: controller,
          focusNode: focusNode,
          enabled: enabled,
          readOnly: readOnly,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          autofillHints: autofillHints,
          inputFormatters: inputFormatters,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          onTap: onTap,
          minLines: minLines,
          maxLines: maxLines,
          textAlignVertical: (maxLines != null && maxLines! > 1) ||
                  (minLines != null && minLines! > 1)
              ? TextAlignVertical.top
              : TextAlignVertical.center,
          style: AppTypography.callout.copyWith(
            color: valueColor ?? AppColors.ink1,
            fontWeight: FontWeight.w400,
          ),
          cursorColor: focusedBorderColor ?? AppColors.primary1,
          decoration: InputDecoration(
            label: _labelWidget,
            hintText: hintText,
            hintMaxLines: hintMaxLines ??
                ((maxLines != null && maxLines! > 1) ? 1 : null),
            floatingLabelBehavior: FloatingLabelBehavior.always,
            alignLabelWithHint: alignLabelWithHint,
            floatingLabelStyle: _labelTextStyle,
            labelStyle: _labelTextStyle,
            hintStyle: hintStyle ??
                AppTypography.callout.copyWith(
                  color: AppColors.ink7,
                  fontWeight: FontWeight.w400,
                ),
            filled: true,
            fillColor: fillColor ?? AppColors.surface,
            isDense: true,
            contentPadding: contentPadding ??
                EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 14.h,
                ),
            prefixIcon: prefix,
            prefixIconConstraints: prefix != null
                ? (prefixIconConstraints ??
                    BoxConstraints(minWidth: 36.w, minHeight: 36.h))
                : null,
            suffixIcon: suffix,
            suffixIconConstraints: suffix != null
                ? (suffixIconConstraints ??
                    BoxConstraints(minWidth: 36.w, minHeight: 36.h))
                : null,
            enabledBorder: _outlineBorder(
              enabledBorderColor ?? AppColors.gray200,
            ),
            focusedBorder: _outlineBorder(
              _hasError
                  ? AppColors.error1
                  : (focusedBorderColor ?? AppColors.primary1),
              width: focusedBorderWidth,
            ),
            disabledBorder: _outlineBorder(
              enabledBorderColor ?? AppColors.gray200,
            ),
            errorBorder: _outlineBorder(AppColors.error1),
            focusedErrorBorder: _outlineBorder(AppColors.error1),
            errorStyle: const TextStyle(height: 0, fontSize: 0),
          ),
        ),
        if (_hasError) ...[
          SizedBox(height: 6.h),
          AppErrorMessage(message: errorText!),
        ],
      ],
    );
  }
}
