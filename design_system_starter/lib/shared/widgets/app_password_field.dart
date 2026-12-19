import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/constants/app_assets.dart';
import 'app_text_field.dart';

/// Password field built on [AppTextField] with an eye visibility toggle.
class AppPasswordField extends StatefulWidget {
  const AppPasswordField({
    super.key,
    required this.label,
    this.controller,
    this.focusNode,
    this.hintText,
    this.errorText,
    this.enabled = true,
    this.isRequired = false,
    this.textInputAction,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
    this.labelBackgroundColor,
    this.fillColor,
  });

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hintText;
  final String? errorText;
  final bool enabled;
  final bool isRequired;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Color? labelBackgroundColor;
  final Color? fillColor;

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      label: widget.label,
      controller: widget.controller,
      focusNode: widget.focusNode,
      hintText: widget.hintText,
      errorText: widget.errorText,
      enabled: widget.enabled,
      isRequired: widget.isRequired,
      obscureText: _obscure,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints ?? const [AutofillHints.password],
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      labelBackgroundColor: widget.labelBackgroundColor,
      fillColor: widget.fillColor,
      suffix: IconButton(
        onPressed: widget.enabled
            ? () => setState(() => _obscure = !_obscure)
            : null,
        icon: SvgPicture.asset(
          _obscure ? AppAssets.eyeOff : AppAssets.eye,
          width: 24.w,
          height: 24.w,
        ),
        splashRadius: 20.r,
        padding: EdgeInsets.zero,
        constraints: BoxConstraints(minWidth: 36.w, minHeight: 36.h),
      ),
    );
  }
}
