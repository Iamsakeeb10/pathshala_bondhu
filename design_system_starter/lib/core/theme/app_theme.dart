import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';

class AppTheme {
  AppTheme._();

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: AppTypography.fontFamily,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: AppColors.ink12,
        secondary: AppColors.secondary,
        onSecondary: AppColors.ink12,
        error: AppColors.error,
        onError: AppColors.ink12,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        outline: AppColors.divider,
      ),
      textTheme: _textTheme(AppColors.textPrimary),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        titleTextStyle: AppTypography.headingSm.copyWith(
          color: AppColors.textPrimary,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.ink12,
          textStyle: AppTypography.subtitleSmSemiBold,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        hintStyle: AppTypography.bodyLg.copyWith(
          color: AppColors.textSecondary,
        ),
        border: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.divider),
          borderRadius: BorderRadius.circular(8),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.divider),
          borderRadius: BorderRadius.circular(8),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.primary),
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      dividerColor: AppColors.divider,
    );
  }

  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: AppTypography.fontFamily,
      scaffoldBackgroundColor: AppColors.darkBackground,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.darkPrimary,
        onPrimary: AppColors.darkTextPrimary,
        secondary: AppColors.darkSecondary,
        onSecondary: AppColors.darkTextPrimary,
        error: AppColors.darkError,
        onError: AppColors.darkTextPrimary,
        surface: AppColors.darkSurface,
        onSurface: AppColors.darkTextPrimary,
        outline: AppColors.darkDivider,
      ),
      textTheme: _textTheme(AppColors.darkTextPrimary),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkSurface,
        foregroundColor: AppColors.darkTextPrimary,
        elevation: 0,
        titleTextStyle: AppTypography.headingSm.copyWith(
          color: AppColors.darkTextPrimary,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.darkPrimary,
          foregroundColor: AppColors.darkTextPrimary,
          textStyle: AppTypography.subtitleSmSemiBold,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSurface,
        hintStyle: AppTypography.bodyLg.copyWith(
          color: AppColors.darkTextSecondary,
        ),
        border: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.darkDivider),
          borderRadius: BorderRadius.circular(8),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.darkDivider),
          borderRadius: BorderRadius.circular(8),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.darkSecondary),
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      dividerColor: AppColors.darkDivider,
    );
  }

  static TextTheme _textTheme(Color color) {
    return TextTheme(
      displayLarge: AppTypography.displayXl.copyWith(color: color),
      displayMedium: AppTypography.displayLg.copyWith(color: color),
      displaySmall: AppTypography.displayMd.copyWith(color: color),
      headlineLarge: AppTypography.headingLg.copyWith(color: color),
      headlineMedium: AppTypography.headingMd.copyWith(color: color),
      headlineSmall: AppTypography.headingSm.copyWith(color: color),
      titleLarge: AppTypography.subtitleSm.copyWith(color: color),
      titleMedium: AppTypography.headline.copyWith(color: color),
      titleSmall: AppTypography.callout.copyWith(color: color),
      bodyLarge: AppTypography.bodyLg.copyWith(color: color),
      bodyMedium: AppTypography.captionLg.copyWith(color: color),
      bodySmall: AppTypography.label.copyWith(color: color),
      labelLarge: AppTypography.calloutSm.copyWith(color: color),
      labelMedium: AppTypography.label.copyWith(color: color),
      labelSmall: AppTypography.captionMd.copyWith(color: color),
    );
  }
}
