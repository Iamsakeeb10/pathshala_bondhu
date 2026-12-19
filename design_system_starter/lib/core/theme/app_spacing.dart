import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppSpacing {
  AppSpacing._();

  static double get xxs => 4.w;
  static double get xs => 8.w;
  static double get sm => 12.w;
  static double get md => 16.w;
  static double get lg => 24.w;
  static double get xl => 32.w;
  static double get xxl => 48.w;

  /// Height (dp) at/below which the avatar top gap is smallest.
  static const double _compactHeight = 640;

  /// Height (dp) at/above which the avatar top gap is full.
  static const double _regularHeight = 800;

  /// Gap above the avatar when the body starts below the app bar (main.dart
  /// layout). Short phones use a tighter value; tall phones get the full 12dp.
  static const double _minAvatarTopGap = 8;
  static const double _maxAvatarTopGap = 12;

  /// Gap between app bar bottom and avatar top.
  ///
  /// Space ABOVE the avatar (not above the card), so the hexagon never clips.
  /// Use with Column-flow heroes where the body starts below the app bar
  /// (`extendBodyBehindAppBar: false`, topInset 0) — same as main.dart.
  static double avatarTopGapFor(double screenHeight) {
    final t = ((screenHeight - _compactHeight) /
            (_regularHeight - _compactHeight))
        .clamp(0.0, 1.0);
    return _minAvatarTopGap + (_maxAvatarTopGap - _minAvatarTopGap) * t;
  }
}
