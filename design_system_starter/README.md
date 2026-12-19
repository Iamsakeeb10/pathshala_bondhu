# Brickbox UI Starter

A runnable Flutter app that recreates the Brickbox HRM visual language from
`../docs/01-COLORS-AND-THEME.md` and `../docs/02-DESIGN-SYSTEM.md`.

Use it as a copy-paste base: the theme layer, shared widgets and the three demo
screens are the real implementations, not mockups.

## Run

```bash
flutter pub get
flutter run
```

Design reference size is `375 × 812` (iPhone X), configured with
`flutter_screenutil` in `lib/app.dart`. Always call `.w` / `.h` / `.sp` / `.r`
at the call site so the layout scales with the reference.

## What's included

```
lib/
  app.dart                     ScreenUtilInit + MaterialApp + status bar
  main.dart
  core/
    constants/app_assets.dart  Asset paths (SVG icons, logo, avatars)
    theme/
      app_colors.dart          Full palette, status colors, semantic aliases
      app_typography.dart      Figtree scale (400/500/600/700)
      app_spacing.dart         4 / 8 / 12 / 16 / 24 / 32 / 48
      app_radius.dart          7 / 8 / 9 / 13 / 16 / 17 / 20 / 24 / 100
      app_theme.dart           Light ThemeData + ColorScheme mapping
      app_system_ui.dart       Status-bar overlay styles
    utils/                     Avatar / logo placeholder guards
  data/demo_data.dart          Demo dashboard + report data
  features/dashboard/
    presentation/widgets/
      dashboard_navy_app_bar.dart
  shared/widgets/              Reusable components (cards, buttons, fields,
                               nav bar, donut chart, legend, hexagon avatar,
                               frosted header, app bars, auth scaffold...)
  screens/
    sign_in_screen.dart        Auth archetype (navy hero + white sheet)
    home_shell.dart            5-tab bottom navigation
    dashboard_screen.dart      Signature navy header + donut summary + feed
    report_screen.dart         Date strip + attendance list
    more_screen.dart           Profile card, quick actions, account menu
    placeholder_screen.dart    Stand-in for out-of-scope tabs
```

## Screens

- **Sign in** — `AuthScaffold`, logo, email/password, remember-me toggle,
  primary CTA. Tapping **Sign in** opens the shell after a short fake delay.
- **Dashboard** — navy `DashboardNavyAppBar`, rounded light sheet, donut chart,
  2×3 metric legend and the attendance feed.
- **Report** — date strip, column header and clean status rows.
- **More** — profile card, two action cards and a menu list with log out.
- **Employees / Pendings** — placeholder tabs so all five nav slots work.

## Copying into another app

1. Copy `lib/core/theme`, `lib/core/constants`, `lib/core/utils`.
2. Copy the `lib/shared/widgets` files you need plus `assets/svg` and
   `assets/fonts` (Figtree).
3. Add `flutter_screenutil`, `flutter_svg`, `fl_chart` and `morphable_shape`
   to `pubspec.yaml`, declare the `assets/svg/` folder and the Figtree family.
4. Wrap the app in `ScreenUtilInit(designSize: Size(375, 812))` and use
   `AppTheme.light()`.

The scroll-driven frosted header logic lives in
`AppScrollFrostedHeaderChrome`; pass a 0–1 `scrollProgress` to
`DashboardNavyAppBar` to blend navy → frosted white as the sheet scrolls up.

## Verify

```bash
flutter analyze
flutter test
```
