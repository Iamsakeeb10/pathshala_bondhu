import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// Standalone tappable link text (e.g. "Forgot password?").
class AppLinkText extends StatelessWidget {
  const AppLinkText({
    super.key,
    required this.label,
    this.onTap,
    this.color,
    this.style,
    this.underlined = false,
  });

  final String label;
  final VoidCallback? onTap;
  final Color? color;
  final TextStyle? style;
  final bool underlined;

  @override
  Widget build(BuildContext context) {
    final resolvedStyle = (style ?? AppTypography.bodyLg).copyWith(
      color: color ?? AppColors.ink4,
      fontWeight: FontWeight.w500,
      decoration: underlined ? TextDecoration.underline : TextDecoration.none,
      decorationColor: color ?? AppColors.ink4,
    );

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Text(label, style: resolvedStyle),
    );
  }
}

/// Inline "prefix + underlined link" pattern (e.g. footer contact us).
class AppInlineLinkText extends StatelessWidget {
  const AppInlineLinkText({
    super.key,
    required this.prefix,
    required this.linkLabel,
    this.onLinkTap,
    this.prefixColor,
    this.linkColor,
    this.style,
  });

  final String prefix;
  final String linkLabel;
  final VoidCallback? onLinkTap;
  final Color? prefixColor;
  final Color? linkColor;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final base = style ?? AppTypography.bodyLg;
    final resolvedPrefixColor = prefixColor ?? AppColors.ink5;
    final resolvedLinkColor = linkColor ?? AppColors.primary1;

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$prefix ',
            style: base.copyWith(
              color: resolvedPrefixColor,
              fontWeight: FontWeight.w400,
            ),
          ),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: GestureDetector(
              onTap: onLinkTap,
              child: Text(
                linkLabel,
                style: base.copyWith(
                  color: resolvedLinkColor,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                  decorationColor: resolvedLinkColor,
                ),
              ),
            ),
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
