import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// System overlay (status bar + navigation bar) styles, kept alongside the
/// other `App*` theme tokens so screens never build a
/// [SystemUiOverlayStyle] inline.
///
/// The app defaults to [statusLight] globally (see `BrickboxApp`); screens with
/// a white [AppBar] must opt into [statusDark] so the status bar icons stay
/// readable.
class AppSystemUi {
  AppSystemUi._();

  /// Dark status bar icons, for screens on a white or light background.
  static const SystemUiOverlayStyle statusDark = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  );

  /// Light status bar icons, for screens on a dark or navy background.
  static const SystemUiOverlayStyle statusLight = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  );
}
