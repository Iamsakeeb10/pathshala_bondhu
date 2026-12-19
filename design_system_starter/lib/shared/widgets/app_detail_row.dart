import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// Label / value row used in profile (and similar) detail lists.
///
/// When [value] is null or blank, [placeholder] is shown in
/// [AppColors.notSetText] so empty fields stay visually distinct.
class AppDetailRow extends StatelessWidget {
  const AppDetailRow({
    super.key,
    required this.label,
    this.value,
    this.placeholder = 'Not set',
    this.valueColor,
    this.showDivider = true,
  });

  final String label;
  final String? value;
  final String placeholder;

  /// Optional override for the value color (e.g. success green for Approved).
  final Color? valueColor;
  final bool showDivider;

  bool get _hasValue => value != null && value!.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final textColor = valueColor ??
        (_hasValue ? AppColors.ink2 : AppColors.ink6);

    return Container(
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(
                bottom: BorderSide(
                  color: AppColors.profileDetailBorder,
                  width: 1,
                ),
              )
            : null,
      ),
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTypography.calloutSm.copyWith(
                color: AppColors.ink2,
              ),
            ),
          ),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: ': ',
                    style: AppTypography.calloutSm.copyWith(
                      color: textColor,
                    ),
                  ),
                  TextSpan(
                    text: _hasValue ? value!.trim() : placeholder,
                    style: AppTypography.calloutSm.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
