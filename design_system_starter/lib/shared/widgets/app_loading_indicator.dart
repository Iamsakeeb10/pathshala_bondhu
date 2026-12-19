import 'package:flutter/cupertino.dart' show CupertinoActivityIndicator;
import 'package:flutter/material.dart';

/// Platform-adaptive loading spinner.
///
/// - iOS: the native [CupertinoActivityIndicator].
/// - Android and other platforms: the Material [CircularProgressIndicator],
///   configured exactly as it was before this widget existed.
///
/// Unlike [CircularProgressIndicator.adaptive], [color] is honoured on iOS, so
/// spinners on coloured buttons (e.g. white on a primary button) stay visible.
///
/// Pass [size] when the spinner sits in a fixed-size box so the iOS indicator
/// matches it; without it the iOS indicator uses the platform default size.
class AppLoadingIndicator extends StatelessWidget {
  const AppLoadingIndicator({
    super.key,
    this.color,
    this.strokeWidth,
    this.size,
  });

  /// Spinner colour. Null uses the theme / platform default.
  final Color? color;

  /// Material ring thickness. Null uses the theme default (as a plain
  /// [CircularProgressIndicator] would). Ignored on iOS.
  final double? strokeWidth;

  /// Diameter used for the iOS indicator. Ignored on Android.
  final double? size;

  /// Default [CupertinoActivityIndicator] radius.
  static const double _defaultCupertinoRadius = 10;

  @override
  Widget build(BuildContext context) {
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      return CupertinoActivityIndicator(
        color: color,
        radius: size == null ? _defaultCupertinoRadius : size! / 2,
      );
    }
    return CircularProgressIndicator(strokeWidth: strokeWidth, color: color);
  }
}
