# Brickbox HRM — Color System & Theme Reference

> Complete color + theming reference extracted from the application source of truth.
>
> Source files audited:
> - `lib/core/theme/app_colors.dart`
> - `lib/core/theme/app_typography.dart`
> - `lib/core/theme/app_theme.dart`
> - `lib/core/theme/app_spacing.dart`
> - `lib/core/theme/app_radius.dart`
> - `lib/core/theme/app_system_ui.dart`
> - `lib/app.dart` (ScreenUtil + `ThemeData` wiring)
>
> Use this file if you only need the palette, type scale, spacing, radius, elevation and theme setup. For component layouts and full UX patterns see `02-DESIGN-SYSTEM.md`.

---

## 1. Brand Overview

| Attribute | Value |
| --- | --- |
| Product | Brickbox HR & Payroll Management (HRM) |
| App name | `BRICKBOX HR` |
| Brand personality | Corporate, trustworthy, clean, dashboard-first |
| Signature look | Deep navy hero + white rounded "sheet" surfaces + cyan/blue accent |
| Primary font | **Figtree** (Regular 400, Medium 500, SemiBold 600, Bold 700) |
| Base design size | `375 × 812` (iPhone X logical canvas, `flutter_screenutil`) |
| Corner language | Soft rounded cards (7–24), fully pill buttons (100) |
| Theme support | Light (default) + dark tokens (dark theme not yet finalized) |

Brand logo palette (from `assets/svg/brickbox_logo.svg`): blues `#004C95 → #0E61AB → #3499E5 → #3FA9F5`, greens `#009245 → #45AB42 → #78BE3F → #8CC63F`, reds `#950801 → #B90500 → #DF0200 → #F60000 → #FF0000`.

---

## 2. Palette at a Glance

| Role | Token | Hex | Usage |
| --- | --- | --- | --- |
| Primary / brand blue | `primary1` / `primary` | `#004C95` | Primary buttons, active nav, links, focus borders |
| Secondary / accent cyan | `secondary1` / `secondary` | `#1DB6DA` | Selected chips, radios, accents, toggles/links accent |
| Success green | `success1` / `success` | `#009245` | Success states, toggle ON, approved, remaining |
| Error red | `error1` / `error` | `#FF0000` | Validation errors, destructive actions |
| Navy hero | `profileHeaderBackground` | `#002E59` (`primary8`) | Dashboard/profile/form app-bar hero |
| App background | `background` | `#F6F6F7` (`gray25`) | Scaffold background |
| Card / surface | `surface` | `#F6F7F7` (`ink12`) | Cards, sheets, app bars |
| Primary text | `textPrimary` | `#0C1116` (`ink1`) | Headlines, primary copy |
| Secondary text | `textSecondary` | `#6E798B` (`ink5`) | Captions, meta, placeholders |
| Divider | `divider` | `#D6DAE1` (`gray200`) | Borders and separators |

---

## 3. Neutral / Gray Ramp

| Token | Hex | Typical use |
| --- | --- | --- |
| `gray25` | `#F6F6F7` | Page background |
| `gray50` | `#F5F6F7` | Search field fill, chart track |
| `gray100` | `#EAECF0` | Muted button fill, app-bar border, image-picker cards |
| `gray200` | `#D6DAE1` | Default input border, dividers |
| `gray300` | `#C1C7D1` | Dotted divider dashes |
| `gray400` | `#ADB5C2` | Muted neutral |
| `gray500` | `#98A2B3` | Muted neutral |
| `gray600` | `#8E99AA` | Muted neutral |
| `gray700` | `#808B9C` | Muted neutral |
| `gray800` | `#758195` | Dark theme divider |
| `grayBackground1` | `#374252` | Dark theme surface |

---

## 4. Ink Ramp (Text & Icons)

| Token | Hex | Typical use |
| --- | --- | --- |
| `ink1` | `#0C1116` | Primary text / icons |
| `ink2` | `#28303B` | Strong secondary text |
| `ink3` | `#3B434D` | Secondary text |
| `ink4` | `#3F4855` | Body / labels |
| `ink5` | `#6E798B` | Secondary / captions (semantic `textSecondary`) |
| `ink6` | `#858E9B` | Placeholder / "Not set" |
| `ink7` | `#959EAB` | Inactive nav, subtle meta |
| `ink8` | `#9AA3B2` | Disabled icon (dark text secondary) |
| `ink9` | `#B0BBC3` | Very muted |
| `ink10` | `#D6DAE1` | Empty chart fill |
| `ink11` | `#EAECF0` | Hairline dividers, nav top border |
| `ink12` | `#F6F7F7` | Card / surface, on-primary text |

---

## 5. Primary Blue Ramp

| Token | Hex | Typical use |
| --- | --- | --- |
| `primary1` | `#004C95` | Brand primary, buttons, active states |
| `primary2` | `#BEDFFF` | Lightest tint |
| `primary3` | `#ABD0F4` | Selected tab border |
| `primary4` | `#98C2EA` | Loading button fill |
| `primary5` | `#72A4D5` | Disabled button fill |
| `primary6` | `#4C87BF` | Mid blue |
| `primary7` | `#003D77` | Deep blue |
| `primary8` | `#002E59` | Navy hero / dark primary |
| `primary9` | `#001E3C` | Deep navy |
| `primary10` | `#00172D` | Splash / dark background |

---

## 6. Secondary Cyan Ramp

| Token | Hex | Typical use |
| --- | --- | --- |
| `secondary1` | `#1DB6DA` | Accent, selected chip/radio, focus border |
| `secondary2` | `#E8F8FB` | Selected pill fill |
| `secondary3` | `#D2F0F8` | Light tint |
| `secondary4` | `#BBE9F4` | Light tint / upload icon |
| `secondary5` | `#4AC5E1` | Mid cyan |
| `secondary6` | `#1792AE` | Deep cyan |
| `secondary7` | `#116D83` | Legend "Expected" |
| `secondary8` | `#0C4957` | Dark secondary / gauge expected |
| `secondary9` | `#093741` | Deep teal |
| `secondary10` | `#06242C` | Darkest teal |

---

## 7. Success Green Ramp

| Token | Hex | Typical use |
| --- | --- | --- |
| `success1` | `#009245` | Success, toggle ON, approved |
| `success2` | `#BBFFDB` | Success toast background |
| `success3` | `#A8F4CC` | Light success |
| `success4` | `#007537` | Deep success |
| `success5` | `#005829` | Deeper |
| `success6` | `#003A1C` | Dark success |
| `success7` | `#002C15` | Very deep |
| `success8` | `#001D0E` | Darkest |

---

## 8. Error Red Ramp

| Token | Hex | Typical use |
| --- | --- | --- |
| `error1` | `#FF0000` | Errors, destructive, required asterisk |
| `error2` | `#FFE5E5` | Error surface tint |
| `error3` | `#FFCCCC` | Error tint |
| `error4` | `#FFB2B2` | Error tint |
| `error5` | `#CC0000` | Deep error |
| `error6` | `#950801` | Logo / destructive |
| `error7` | `#990000` | Deep error |
| `error8` | `#660000` | Dark error |
| `error9` | `#4D0000` | Very deep |
| `error10` | `#330000` | Darkest |

---

## 9. Attendance / Status Colors

These use iOS-system-like hues and sit outside the core ramps.

| Token | Hex | Meaning |
| --- | --- | --- |
| `statusPresent` | `#00A950` | Present / On Time arc |
| `statusPresentIndicator` | `#009245` | Present legend bar |
| `statusLateEntry` | `#FF392B` | Late entry, calendar late day, destructive |
| `statusEarlyExit` | `#BA47FF` | Early exit |
| `statusAbsent` | `#FF9500` | Absent |
| `statusOnLeave` | `#5856D6` | On leave |
| `statusOffDay` | `#C2976A` | Day off |
| `chartTrack` | `#F5F6F7` | Donut track |
| `chartEmptyFill` | `#D6DAE1` | Empty donut band |
| `leaveUsed` | `#FF9500` | Used leave bar |
| `leaveRemaining` | `#009245` | Remaining leave bar |
| `timelineSuccess` | `#00A950` | Approved timeline node |
| `timelinePendingBorder` | `#8F97A2` | Pending timeline ring |
| `destructiveAction` | `#FF392B` | Delete / logout |

### Data-viz extras

| Token | Hex | Meaning |
| --- | --- | --- |
| Gauge worked | `#30B0C7` | Work-hours arc (worked) |
| Gauge expected (arc) | `#0C4957` | Work-hours arc (expected) |
| Gauge expected (legend) | `#116D83` | Work-hours legend |
| Personal dashboard accent | `#F2C321` | Decorative hero accent |
| Personal dashboard accent | `#30B0C7` | Decorative hero accent |
| Personal dashboard accent | `#1F9E91` | Decorative hero accent |

---

## 10. Contextual / Surface Tokens

| Token | Value | Purpose |
| --- | --- | --- |
| `searchResultsBackground` | `#F0EFF4` | Backdrop behind search results / list pages |
| `pendingEmptyBackground` | `#F0EFF4` | Empty pending tab |
| `pendingEmptyText` | `#000000` @ 12% | Empty state copy |
| `selectionSheetBackground` | `#F5F7F9` | Bottom-sheet page background |
| `selectionItemDivider` | `#D6D6D6` @ 50% | Option dividers |
| `selectionListShadow` | `#000000` @ 3% | Option card shadow |
| `selectionRadioSelected` | `#1DB6DA` | Selected radio |
| `selectionRadioUnselectedBorder` | `#6F717A` | Unselected radio border |
| `imagePickerActionBackground` | `#EAECF0` | Image picker card |
| `imagePickerHandle` | `#D6D6D6` | Sheet drag handle |
| `calendarWeekday` | `#242F3E` | Weekday letters |
| `calendarDisabledDay` | `#B4B9C1` | Out-of-month / disabled day |
| `calendarSelectedDay` | `#00A950` | Selected day |
| `calendarLateDay` | `#FF392B` | Late/highlighted day |
| `successDialogBody` | `#697483` | Dialog body copy |
| `successDialogButtonBackground` | `#EAECF0` | Dialog "Ok" pill |
| `logoutCancelButtonBackground` | `#EAECF0` | Cancel pill |
| `feedMetaSeparator` / `pendingMetaSeparator` | `#B0B8C3` | Dot between meta values |
| `headingInk` | `#0F1D1F` | Section headings |
| `pendingListDivider` | `#D9DDE3` @ 73% (`0xBAD9DDE3`) | Pending list divider |
| `dashboardAppBarBorder` | `#D9DDE3` @ 73% (`0xBAD9DDE3`) | Scrolled app-bar border |
| `pendingNameText` | `#0F1D1F` | Pending employee name |
| `pendingDateText` | `#6E798B` | Pending date/duration |
| `profileHeaderBackground` | `#002E59` | Navy hero behind floating profile card |
| `profileTabSelectedBorder` | `#ABD0F4` | Selected Fingerprints/RFID tab |
| `profileDetailBorder` | `#D6DAE1` | Profile detail row border |
| `notSetText` | `#858E9B` | "Not set" placeholder |
| `editFieldBorder` | `#D6DAE1` | Edit-profile field outline |
| `editFieldValue` | `#0F1D1F` | Edit-profile value |
| `editFieldLabel` | `#28303B` | Edit-profile label |
| `editProfileFooterBorder` | `#BEBEBE` | Sticky footer top border |
| `editDialogFocusBorder` | `#1DB6DA` | Focused dialog field |
| `reportDateFilterBorder` | `#D9DDE3` @ 73% | Report date bar border |
| `reportDateIconColor` | `#3A3A3F` | Report date icons |
| `reportListDivider` | `#F0EFF4` | Report list divider |
| `reportDayIconBg` | `#EAECF0` | Report day icon plate |
| `reportDetailsBackIconColor` | `#0F1D1F` | Details back icon |

### Misc inline literals found in components

| Value | Where | Purpose |
| --- | --- | --- |
| `#E4E2DF` | Hexagon avatar / profile sheet | Avatar photo backdrop grey |
| `#B0B8C3` | Toggle switch | OFF track |
| `#D5D5DD` | Page dots | Inactive dot |
| `#FFF6E8` | Offline banner | Offline strip background |
| `#8A5A12` | Offline banner | Offline strip text/icon |
| `#D6DAE1` | Org logo ring | Grey ring behind logo |
| `#F5F5F5` / `#E8E8E8` | Profile/mobile-punch screens | Decorative map/photo neutrals |
| `#E7EDED` | Employee month card | Soft card tint |
| `#0C1116` @ 18% (`0x2E0C1116`) | Report header | Drop shadow |
| `#000000` @ 3% (`0x08000000`) | Selection list | Soft shadow |
| `#000000` @ 4% (`0x0A000000`) | Cards / sheets | Elevated shadow |
| `#000000` @ 8% (`0x14000000`) | Floating card | Hero shadow |
| `#000000` @ 10% (`0x1A000000`) | Donut center / toggle knob | Small shadow |
| `#000000` @ 26% (`0x26000000`) | Punch map | Map overlay shadow |
| `#000000` @ 16% / 12% (`0x2B000000`, `0x1F000000`) | Overlay select | Menu shadow |

---

## 11. Semantic Aliases (Light Theme)

| Alias | Resolves to | Hex |
| --- | --- | --- |
| `primary` | `primary1` | `#004C95` |
| `secondary` | `secondary1` | `#1DB6DA` |
| `success` | `success1` | `#009245` |
| `error` | `error1` | `#FF0000` |
| `textPrimary` | `ink1` | `#0C1116` |
| `textSecondary` | `ink5` | `#6E798B` |
| `background` | `gray25` | `#F6F6F7` |
| `surface` | `ink12` | `#F6F7F7` |
| `divider` | `gray200` | `#D6DAE1` |

---

## 12. Dark Theme Tokens (work in progress)

The codebase defines dark tokens but marks them `TODO: dark mode tokens`. Dark theme exists structurally but should be considered unfinished.

| Token | Hex | Notes |
| --- | --- | --- |
| `darkPrimary` | `primary8` `#002E59` | Deep navy primary |
| `darkSecondary` | `secondary8` `#0C4957` | Deep teal |
| `darkSuccess` | `success6` `#003A1C` | Deep green |
| `darkError` | `error8` `#660000` | Deep red |
| `darkTextPrimary` | `ink12` `#F6F7F7` | Off-white |
| `darkTextSecondary` | `ink8` `#9AA3B2` | Muted grey |
| `darkBackground` | `primary10` `#00172D` | Very dark navy |
| `darkSurface` | `grayBackground1` `#374252` | Slate surface |
| `darkDivider` | `gray800` `#758195` | Slate divider |

---

## 13. Gradients

The app is intentionally mostly flat. Only two functional gradients exist.

### Attendance summary "glass" underlay
Faked frosted-glass edge where the navy hero meets the white summary sheet:

- Above the sheet edge: white 90% blended over navy `#002E59`
- Below: white 90% blended over `#F0EFF4`
- Linear, top → bottom
- Boundary at `126dp` from card top, softened across `~40dp`
- Fully opaque (no live backdrop filter) to keep scrolling smooth

```dart
LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [
    Color.alphaBlend(Colors.white.withValues(alpha: 0.9), AppColors.profileHeaderBackground),
    Color.alphaBlend(Colors.white.withValues(alpha: 0.9), AppColors.searchResultsBackground),
  ],
  stops: [(boundary - spread) / height, 1.0],
)
```

### Press-and-hold punch ring
A `SweepGradient` progress ring is used on the Mobile Punch hold button (see component list in `02-DESIGN-SYSTEM.md`).

---

## 14. Elevation, Shadows & Blur

### Shadow presets

| Preset | Color | Offset | Blur | Spread | Used by |
| --- | --- | --- | --- | --- | --- |
| Card | `#000000` 4% | `(0, 4)` | `10` | – | `AppCard`, action cards, tab cards |
| Floating card / hero | `#000000` 8% | `(0, 6)` | `16` | – | Profile / apply-identity floating card |
| Hero photo | `#000000` 4% | `(0, 12.27)` | `30.67` | – | Floating profile photo |
| Donut center disc | `#000000` 10% | `(0, 1)` | `28` | – | White "Total" hole |
| Toggle knob | `#000000` 10% | `(0, 1)` | `2` | – | Switch knob |
| Selection list | `#000000` 3% | `(0, 5)` | `24` | `3` | Option list card |
| Report header | `#0C1116` 18% | `(0, 2)` | `3` | – | Report filter bar |
| Overlay menu | `#000000` 16%/12% | – | – | – | Select dropdown |

### Frosted glass / blur

| Surface | Fill | Blur sigma | Border |
| --- | --- | --- | --- |
| Scroll-aware app bar (frosted) | `#FFFFFF` @ 90% | `32` | `#EAECF0` 1px bottom (fades in late) |
| Frosted card | configurable fill (usually white) | `20` | – |
| Dashboard nav bar | white @ 90% | `32` | `#EAECF0` |
| Modal barrier | `#000000` @ 45% | – | – |
| Profile sheet barrier | `Colors.black54` | – | – |

Frosting rule: app bars rest as solid navy, then `Color.lerp(navy, white90, t)` with `Curves.easeInOut`; the bottom border only appears in the last 20% of the scroll progress (`Interval(0.8, 1.0)`). Status-bar icons flip from light to dark at progress `0.5`.

---

## 15. Typography

### Font

**Figtree** — bundled assets:
- `assets/fonts/Figtree-Regular.ttf` (400)
- `assets/fonts/Figtree-Medium.ttf` (500)
- `assets/fonts/Figtree-SemiBold.ttf` (600)
- `assets/fonts/Figtree-Bold.ttf` (700)

Default weight is **500 (Medium)**. Sizes are responsive via `.sp` (`minTextAdapt: true`).

### Type scale

| Token | Size | Line height | Letter spacing | Weight | Use |
| --- | --- | --- | --- | --- | --- |
| `displayXxl` | 72 | 82 | -0.5 | 500 | Marketing / hero |
| `displayXl` | 60 | 72 | -0.5 | 500 | Large display |
| `displayLg` | 48 | 58 | -0.5 | 500 | Display |
| `displayMd` | 40 | 48 | -0.5 | 500 | Display |
| `displaySm` | 36 | 46 | -0.5 | 500 | Display |
| `displayXs` | 32 | 40 | -0.5 | 500 | Display |
| `headingLg` | 28 | 34 | 0 | 500 | Page headings |
| `headingMd` | 24 | 30 | 0 | 500 | Screen titles (e.g. "Sign in") |
| `headingSm` | 20 | 26 | 0 | 500 | App-bar titles (Material mapping) |
| `subtitleSm` | 18 | 24 | 0 | 500 | Large subtitle |
| `subtitleSmSemiBold` | 18 | 24 | 0 | 600 | Section titles, app bars, sheet titles |
| `headline` | 17 | 23 | 0 | 500 | Card titles, list names |
| `callout` | 16 | 22 | 0 | 500 | Body / menu items / buttons |
| `calloutSm` | 14 | 20 | 0 | 500 | Small body, detail rows, labels |
| `bodyLg` | 14 | 20 | 0 | 500 | Body |
| `captionLg` | 13 | 18 | 0 | 500 | Captions / location |
| `label` | 12 | 18 | 0 | 500 | Meta / badges |
| `captionMd` | 11 | 16 | 0 | 500 | Nav labels / hints |
| `captionSm` | 9 | 10 | 0 | 500 | Micro copy |

> Note: `height` is computed as `lineHeight / size`, so the values in the table are the intended line-heights, not raw Flutter `height` multipliers.

### Material `TextTheme` mapping

| Material style | App token |
| --- | --- |
| `displayLarge` | `displayXl` |
| `displayMedium` | `displayLg` |
| `displaySmall` | `displayMd` |
| `headlineLarge` | `headingLg` |
| `headlineMedium` | `headingMd` |
| `headlineSmall` | `headingSm` |
| `titleLarge` | `subtitleSm` |
| `titleMedium` | `headline` |
| `titleSmall` | `callout` |
| `bodyLarge` | `bodyLg` |
| `bodyMedium` | `captionLg` |
| `bodySmall` | `label` |
| `labelLarge` | `calloutSm` |
| `labelMedium` | `label` |
| `labelSmall` | `captionMd` |

### Common overrides seen in UI

- Section headers: `subtitleSmSemiBold` (18/24, w600) `#0F1D1F`
- Numeric metrics: `headline` (17/23, w700) `#0C1116`
- Dialog title: `subtitleSm` (18/24, w700)
- Filter/tab labels: `callout` (16/22, w500/600)
- Floating field label: `calloutSm` but `fontSize: 18sp`, w600, `#3F4855`

---

## 16. Spacing Scale

All values use `.w` (responsive width scaling).

| Token | Value |
| --- | --- |
| `xxs` | 4 |
| `xs` | 8 |
| `sm` | 12 |
| `md` | 16 |
| `lg` | 24 |
| `xl` | 32 |
| `xxl` | 48 |

Additional rules:
- Standard page horizontal inset: **16dp**
- Standard card padding: **12dp** (`AppCard` default) or **16dp** (profile/action cards)
- Standard row gap: **12dp**
- Standard section gap: **16–20dp**
- List row vertical padding: **12dp**
- Button height: **48dp**
- Avatar top gap under app bar: interpolates **8 → 12dp** as screen height goes **640 → 800dp**

---

## 17. Radius Scale

All values use `.r`.

| Token | Value | Use |
| --- | --- | --- |
| `xs` | 7 | Dashboard list cards |
| `sm` | 8 | Inputs, small surfaces, option list |
| `smPlus` | 9 | Image-picker cards, labeled fields |
| `mdMinus` | 13 | Bottom sheets, dialogs |
| `md` | 16 | Profile/action cards, summary card |
| `mdPlus` | 17 | Success/confirm dialogs |
| `xl` | 20 | Floating profile card |
| `lg` | 24 | Large panels, auth sheet top |
| `pill` | 100 | Buttons, chips, search field |

Other geometry:
- Navy header bottom radius: **30** (floating hero pattern)
- Bottom-nav active indicator bottom radius: **23**
- Progress bars / page dots / toggle track: **100** (`pill`)
- Metric legend bars: **4**

---

## 18. Responsiveness / ScreenUtil

```dart
ScreenUtilInit(
  designSize: const Size(375, 812),
  minTextAdapt: true,
  splitScreenMode: true,
  builder: (context, child) => MaterialApp.router(...),
);
```

Conventions:
- `.w` for horizontal sizes/spacing
- `.h` for vertical sizes/height
- `.r` for radii and square icons
- `.sp` for font sizes
- Auth/form content max width: **480dp**
- Auth bottom sheet min height: **428dp**
- Calendar/segmented tab labels use `FittedBox(fit: BoxFit.scaleDown)` to survive large text

---

## 19. Theme Wiring (Flutter)

### Light theme

```dart
ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  fontFamily: 'Figtree',
  scaffoldBackgroundColor: AppColors.background, // #F6F6F7
  colorScheme: const ColorScheme.light(
    primary: AppColors.primary,      // #004C95
    onPrimary: AppColors.ink12,      // #F6F7F7
    secondary: AppColors.secondary,  // #1DB6DA
    onSecondary: AppColors.ink12,
    error: AppColors.error,          // #FF0000
    onError: AppColors.ink12,
    surface: AppColors.surface,      // #F6F7F7
    onSurface: AppColors.textPrimary,// #0C1116
    outline: AppColors.divider,      // #D6DAE1
  ),
  appBarTheme: AppBarTheme(
    backgroundColor: AppColors.surface,
    foregroundColor: AppColors.textPrimary,
    elevation: 0,
    titleTextStyle: AppTypography.headingSm.copyWith(color: AppColors.textPrimary),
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
    hintStyle: AppTypography.bodyLg.copyWith(color: AppColors.textSecondary),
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
)
```

### Dark theme (structure)

Same shape as light, swapping to the dark tokens (`darkBackground`, `darkSurface`, `darkDivider`, `darkPrimary`, `darkSecondary`, `darkTextPrimary`, `darkTextSecondary`). Marked TODO in source — do not treat as production-complete.

### App-level

```dart
MaterialApp.router(
  title: 'BRICKBOX HR',
  debugShowCheckedModeBanner: false,
  theme: AppTheme.light(),
  darkTheme: AppTheme.dark(),
  themeMode: ref.watch(themeModeProvider),
  // Figtree is set by ThemeData.fontFamily
)
```

---

## 20. System UI (Status / Navigation Bars)

| Style | When | Status icons | Nav bar |
| --- | --- | --- | --- |
| `statusLight` | Dark/navy backgrounds (global default, splash, navy heroes) | Light | White bg + dark icons |
| `statusDark` | White/light backgrounds | Dark | White bg + dark icons |
| Splash | `#00172D` background | Light | Dark navy + light icons |

App bars flip to dark status icons after frost progress `0.5`.

---

## 21. Color Usage Rules

**Do**
- Use semantic aliases (`primary`, `success`, …) before raw ramps in feature code.
- Keep surfaces white/off-white on a `#F6F6F7` page.
- Use `#004C95` for exactly one primary action per view.
- Use status colors only for their attendance meaning.
- Keep chart colors strictly mapped (see table in section 9).
- Use `#0F1D1F` (`headingInk`) for dashboard section headings, not `#0C1116`.

**Don't**
- Don't use `statusLateEntry` (`#FF392B`) as a general brand red — use `error1` for validation.
- Don't mix `statusPresent` (`#00A950`) and `statusPresentIndicator` (`#009245`); both are intentional and should be preserved as designed.
- Don't introduce gradients except the documented glass underlay / punch ring.
- Don't use pure black text; minimum is `ink1` `#0C1116`.
- Don't hardcode radii/spacing — use `AppRadius` / `AppSpacing`.

---

## 22. Accessibility Notes

- Primary text (`#0C1116`) on white: ~19:1 — excellent.
- Secondary text (`#6E798B`) on white: ~4.6:1 — passes AA for normal text.
- Placeholder (`#858E9B`) on white: ~3.3:1 — acceptable for placeholders only.
- `primary1` (`#004C95`) white text: ~7.4:1 — excellent.
- `secondary1` (`#1DB6DA`) used as border/radio accent, not body text.
- Status colors are paired with text labels/icons, never color-only.
- Minimum icon touch target: **44dp** (`AppCircleIconButton`), most IconButtons 48dp.
- Text scaling supported with `FittedBox`/`minTextAdapt`; avoid fixed heights around text.

---

## 23. Quick Copy-Paste Tokens

### CSS variables

```css
:root {
  /* Brand */
  --bb-primary: #004C95;
  --bb-primary-dark: #002E59;
  --bb-navy: #00172D;
  --bb-secondary: #1DB6DA;
  --bb-success: #009245;
  --bb-error: #FF0000;

  /* Ink */
  --bb-ink-1: #0C1116;
  --bb-ink-2: #28303B;
  --bb-ink-4: #3F4855;
  --bb-ink-5: #6E798B;
  --bb-ink-6: #858E9B;
  --bb-ink-7: #959EAB;
  --bb-ink-11: #EAECF0;
  --bb-ink-12: #F6F7F7;

  /* Neutrals */
  --bb-bg: #F6F6F7;
  --bb-surface: #F6F7F7;
  --bb-card: #FFFFFF;
  --bb-gray-50: #F5F6F7;
  --bb-gray-100: #EAECF0;
  --bb-gray-200: #D6DAE1;
  --bb-search-bg: #F0EFF4;
  --bb-sheet-bg: #F5F7F9;

  /* Status */
  --bb-present: #00A950;
  --bb-late: #FF392B;
  --bb-early-exit: #BA47FF;
  --bb-absent: #FF9500;
  --bb-on-leave: #5856D6;
  --bb-off-day: #C2976A;
  --bb-heading: #0F1D1F;

  /* Shape */
  --bb-radius-card: 7px;
  --bb-radius-input: 8px;
  --bb-radius-sheet: 13px;
  --bb-radius-profile-card: 16px;
  --bb-radius-dialog: 17px;
  --bb-radius-floating: 20px;
  --bb-radius-pill: 100px;

  /* Type */
  --bb-font: "Figtree", system-ui, sans-serif;
}
```

### Flutter imports

```dart
import 'core/theme/app_colors.dart';
import 'core/theme/app_typography.dart';
import 'core/theme/app_spacing.dart';
import 'core/theme/app_radius.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_system_ui.dart';
```
