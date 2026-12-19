import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppTypography {
  AppTypography._();

  static const String fontFamily = 'Figtree';

  static TextStyle _style({
    required double size,
    required double lineHeight,
    double letterSpacing = 0,
    FontWeight fontWeight = FontWeight.w500,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: size.sp,
      height: lineHeight / size,
      letterSpacing: letterSpacing.sp,
      fontWeight: fontWeight,
    );
  }

  static TextStyle get displayXxl =>
      _style(size: 72, lineHeight: 82, letterSpacing: -0.5);
  static TextStyle get displayXl =>
      _style(size: 60, lineHeight: 72, letterSpacing: -0.5);
  static TextStyle get displayLg =>
      _style(size: 48, lineHeight: 58, letterSpacing: -0.5);
  static TextStyle get displayMd =>
      _style(size: 40, lineHeight: 48, letterSpacing: -0.5);
  static TextStyle get displaySm =>
      _style(size: 36, lineHeight: 46, letterSpacing: -0.5);
  static TextStyle get displayXs =>
      _style(size: 32, lineHeight: 40, letterSpacing: -0.5);

  static TextStyle get headingLg => _style(size: 28, lineHeight: 34);
  static TextStyle get headingMd => _style(size: 24, lineHeight: 30);
  static TextStyle get headingSm => _style(size: 20, lineHeight: 26);

  static TextStyle get subtitleSm => _style(size: 18, lineHeight: 24);
  static TextStyle get subtitleSmSemiBold => _style(
        size: 18,
        lineHeight: 24,
        fontWeight: FontWeight.w600,
      );

  static TextStyle get headline => _style(size: 17, lineHeight: 23);
  static TextStyle get callout => _style(size: 16, lineHeight: 22);
  static TextStyle get calloutSm => _style(size: 14, lineHeight: 20);
  static TextStyle get bodyLg => _style(size: 14, lineHeight: 20);
  static TextStyle get captionLg => _style(size: 13, lineHeight: 18);
  static TextStyle get label => _style(size: 12, lineHeight: 18);
  static TextStyle get captionMd => _style(size: 11, lineHeight: 16);
  static TextStyle get captionSm => _style(size: 9, lineHeight: 10);
}
