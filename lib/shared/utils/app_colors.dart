import 'package:flutter/material.dart';

/// Centralized color palette for Pathshala Bondhu.
///
/// Tokens come from [NEW_COLORS.md]: warm white page, forest ink, one primary
/// green. Existing names (`primary`, `backgroundLight`, …) stay so feature
/// screens can keep compiling while the visual language changes.
class AppColors {
  AppColors._();

  // Brand from NEW_COLORS.md
  static const Color black = Color(0xFF000000);
  static const Color darkGreen = Color(0xFF17261D);
  static const Color white = Color(0xFFFFFFFF);
  static const Color white94 = Color(0xF0FFFFFF);
  static const Color lightSage = Color(0xFFDFE7DC);
  static const Color mutedGreenGray = Color(0xFF4A5A50);
  static const Color forestGreen = Color(0xFF245A2E);
  static const Color softGreenBg = Color(0xFFF3F7F1);
  static const Color primaryGreen = Color(0xFF2F6E3A);
  static const Color warmWhite = Color(0xFFFFFEFB);
  static const Color lightGrayGreen = Color(0xFFE4E9E1);
  static const Color errorRed = Color(0xFFB3261E);
  static const Color softRed = Color(0xFFE3A39E);
  static const Color softBlue = Color(0xFFC9D8E8);
  static const Color white82 = Color(0xD1FFFFFF);

  // Semantic aliases used across the app
  static const Color primary = primaryGreen;
  static const Color primaryLight = lightSage;
  static const Color primaryDark = forestGreen;

  static const Color secondary = primaryGreen;
  static const Color secondaryLight = lightSage;
  static const Color secondaryDark = forestGreen;

  static const Color accent = forestGreen;
  static const Color accentLight = lightSage;
  static const Color accentDark = darkGreen;

  static const Color backgroundLight = warmWhite;
  static const Color backgroundDark = darkGreen;
  static const Color surfaceLight = white;
  static const Color surfaceDark = Color(0xFF1E3226);

  /// Page canvas used by onboarding and every other screen body.
  static const Color pageLight = warmWhite;
  static const Color pageDark = darkGreen;

  /// Soft container tints used on dashboard cards.
  static const Color secondaryContainer = Color(0xFFCFE9D2);
  static const Color onSecondaryContainer = Color(0xFF054825);
  static const Color warningContainer = Color(0xFFFEF3C7);
  static const Color onWarningContainer = Color(0xFF78350F);

  static const Color textPrimary = darkGreen;
  static const Color textSecondary = mutedGreenGray;
  static const Color textDark = warmWhite;
  static const Color textDarkSecondary = Color(0xFFC5D0C4);

  static const Color success = primaryGreen;
  static const Color warning = mutedGreenGray;
  static const Color error = errorRed;
  static const Color info = forestGreen;

  static const Color onPrimary = white;

  // Role colors collapsed to brand green (no rainbow roles)
  static const Color admin = primaryGreen;
  static const Color teacher = primaryGreen;
  static const Color student = primaryGreen;

  // Sage-tinted neutrals
  static const Color grey50 = Color(0xFFF7FAF6);
  static const Color grey100 = lightGrayGreen;
  static const Color grey200 = Color(0xFFD5DDD2);
  static const Color grey300 = Color(0xFFB7C2B4);
  static const Color grey400 = Color(0xFF8A9788);
  static const Color grey500 = mutedGreenGray;
  static const Color grey600 = Color(0xFF3D4C43);
  static const Color grey700 = Color(0xFF2C3A32);
  static const Color grey800 = Color(0xFF1E3226);
  static const Color grey900 = darkGreen;

  /// Hairline that stays visible on the off-white page without looking heavy.
  static const Color border = Color(0xFFE4E9E1);
  static const Color borderDark = Color(0xFF2F4638);

  static const Color divider = border;
  static const Color dividerDark = Color(0xFF2F4638);

  /// Page canvas that follows the current theme brightness.
  static Color pageOf(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? pageDark
        : pageLight;
  }

  /// Surface that follows the current theme brightness.
  static Color surfaceOf(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? surfaceDark
        : surfaceLight;
  }

  /// Primary ink that follows the current theme brightness.
  static Color inkOf(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? textDark
        : textPrimary;
  }

  /// Secondary ink that follows the current theme brightness.
  static Color mutedOf(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? textDarkSecondary
        : textSecondary;
  }

  /// Hairline that follows the current theme brightness.
  static Color warningContainerOf(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF3D3218)
        : warningContainer;
  }

  static Color onWarningContainerOf(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFF6D98B)
        : onWarningContainer;
  }

  static Color borderOf(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? borderDark
        : border;
  }
}
