import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Corner radius scale, kept alongside [AppSpacing] so call sites never
/// hardcode a raw number.
class AppRadius {
  AppRadius._();

  /// Cards on the dashboard.
  static double get xs => 7.r;

  /// Inputs and small surfaces.
  static double get sm => 8.r;

  /// Image-picker action cards (Figma 9px).
  static double get smPlus => 9.r;

  /// Dialogs and image-picker sheet corners (Figma 13px).
  static double get mdMinus => 13.r;

  /// Profile action / biometric cards.
  static double get md => 16.r;

  /// Success confirmation dialogs (Figma 17px).
  static double get mdPlus => 17.r;

  /// Floating profile card.
  static double get xl => 20.r;

  /// Bottom sheets and large panels.
  static double get lg => 24.r;

  /// Pill shape for buttons and chips.
  static double get pill => 100.r;
}
