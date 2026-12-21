import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../shared/utils/app_colors.dart';

/// Locale-aware type, matching Amol Tracker:
/// English uses Plus Jakarta Sans; Bangla uses Hind Siliguri with
/// Noto Sans Bengali as fallback for numerals.
class AppTypography {
  AppTypography._();

  static const String latinFontFamily = 'PlusJakartaSans';
  static const String banglaFontFamily = 'HindSiliguri';
  static const String banglaNumericFontFamily = 'NotoSansBengali';

  static bool _isBn(Locale locale) => locale.languageCode == 'bn';

  static String fontFamilyFor(Locale locale) {
    return _isBn(locale) ? banglaFontFamily : latinFontFamily;
  }

  static List<String>? fontFamilyFallbackFor(Locale locale) {
    return _isBn(locale) ? const [banglaNumericFontFamily] : null;
  }

  static TextTheme textTheme({required bool isDark, required Locale locale}) {
    final ink = isDark ? AppColors.textDark : AppColors.textPrimary;
    final muted = isDark
        ? AppColors.textDarkSecondary
        : AppColors.textSecondary;
    final family = fontFamilyFor(locale);
    final fallback = fontFamilyFallbackFor(locale);

    TextStyle style({
      required double size,
      required FontWeight weight,
      required Color color,
      double height = 1.35,
    }) {
      return TextStyle(
        fontFamily: family,
        fontFamilyFallback: fallback,
        fontSize: size.sp,
        fontWeight: weight,
        color: color,
        height: height,
      );
    }

    return TextTheme(
      displayLarge: style(size: 32, weight: FontWeight.w600, color: ink),
      displayMedium: style(size: 28, weight: FontWeight.w600, color: ink),
      displaySmall: style(size: 24, weight: FontWeight.w600, color: ink),
      headlineLarge: style(size: 22, weight: FontWeight.w600, color: ink),
      headlineMedium: style(size: 20, weight: FontWeight.w600, color: ink),
      headlineSmall: style(size: 18, weight: FontWeight.w600, color: ink),
      titleLarge: style(size: 16, weight: FontWeight.w600, color: ink),
      titleMedium: style(size: 14, weight: FontWeight.w500, color: muted),
      titleSmall: style(size: 12, weight: FontWeight.w500, color: muted),
      bodyLarge: style(size: 16, weight: FontWeight.w400, color: ink),
      bodyMedium: style(size: 14, weight: FontWeight.w400, color: muted),
      bodySmall: style(size: 12, weight: FontWeight.w400, color: muted),
      labelLarge: style(size: 16, weight: FontWeight.w600, color: ink),
      labelMedium: style(size: 14, weight: FontWeight.w500, color: ink),
      labelSmall: style(size: 12, weight: FontWeight.w500, color: muted),
    );
  }
}
