# Brickbox HRM — Complete Design System & UI/UX Guide

> A full, implementation-grade breakdown of the Brickbox HRM mobile design system: layout, navigation, screen archetypes, every shared component, data visualization, motion, accessibility, assets and recreation checklist.
>
> Companion file: `01-COLORS-AND-THEME.md` (palette, type scale, spacing, radius, elevation, theme setup).
>
> Source directories audited: `lib/core/theme`, `lib/shared/widgets`, `lib/features/**/presentation`, `assets/`, `screenshots/`.

---

## 1. Product Context

Brickbox HRM is a role-based HR, attendance and payroll companion app.

| Aspect | Summary |
| --- | --- |
| Users | Admin, HR Manager, Line Manager, Employee (staff), multi-workspace admins |
| Core jobs | Punch in/out, attendance summary, reports, leave / late / early-exit requests, approvals, employee directory, org administration, profile management |
| Platforms | iOS, Android, web, macOS, Windows (Flutter) |
| Visual identity | Navy "hero" chrome + white rounded sheets + blue/cyan accent + Figtree |
| Density | Comfortable mobile first; cards, pill actions, generous whitespace |
| Dashboard pattern | Navy header with org logo + hexagon avatar, then a rounded light sheet holding a swipeable donut chart and attendance feed |
| Navigation | 5-tab bottom bar (Dashboard, Report, Employee, Pendings, More) with permission-gated tabs |

### Key reference screenshots
- `screenshots/ipad_home.png` — Sign in (navy hero + white rounded sheet)
- `screenshots/ipad_current.png` — Admin dashboard (navy header, donut summary, legend, attendance feed, bottom nav)
- `screenshots/ipad_attendance_report.png` — Attendance report list with date strip and 3-column table

---

## 2. Design Principles

1. **Navy frame, light content.** Dark navy anchors identity; content lives on white/off-white rounded sheets. This creates depth without heavy shadows.
2. **One primary action.** Each screen has a single filled blue pill action; everything else is white, grey or text.
3. **Soft, not bubbly.** Radii are moderate (7–24) on cards but fully pill on interactive controls.
4. **Status is color-coded and labeled.** Attendance statuses always pair a hue with a text label/icon.
5. **Information hierarchy through ink ramp.** `ink1 → ink5 → ink7` carries emphasis; avoid decorative color in text.
6. **Frosted, not flat, on scroll.** Headers transition navy → frosted white via blur as content reaches them.
7. **Numbers are heroes.** Metrics use 17/23 bold ink; labels recede to 14/20 `ink5`.
8. **Friendly density.** 12–16dp card padding, 12dp gaps, 48dp action rows.
9. **Motion is short and functional.** 180–280ms, `easeInOut` / `easeOutCubic`; no decorative bounces on primary flows.
10. **Accessible by default.** 44dp minimum touch targets, text scaling, semantic labels on icon-only controls.

---

## 3. Layout System

### 3.1 Canvas & scaling
- Base canvas: **375 × 812** via `flutter_screenutil`.
- `.w` / `.h` / `.r` / `.sp` across all dimensions.
- `minTextAdapt: true`, `splitScreenMode: true`.
- Auth/forms constrained to `maxWidth: 480dp`.
- Content horizontal padding: **16dp** standard.

### 3.2 Page anatomy

```
Status bar (transparent, light or dark icons)
┌─────────────────────────────────────────────┐
│ App bar (56dp)                               │  white, navy, or frosted
├─────────────────────────────────────────────┤
│ Optional connectivity banner (40dp)          │  cream / mint
├─────────────────────────────────────────────┤
│ Scroll body                                  │  bg #F6F6F7 or #F0EFF4
│   16dp side padding                          │
│   section gap 16–20dp                        │
│   cards 7–16dp radius, white, 4% shadow      │
├─────────────────────────────────────────────┤
│ Bottom nav (SafeArea)                        │  white, 1px top border
└─────────────────────────────────────────────┘
```

### 3.3 Vertical rhythm
- Section title → content: 12dp
- Between cards: 12dp
- Between sections: 16–20dp
- List rows: 12dp vertical padding, 16dp horizontal
- Page bottom padding: 24dp + safe area

### 3.4 App bar heights
| Bar | Height |
| --- | --- |
| Standard `EmployeeAppBar` | 56 + 1 divider |
| `AppProfileAppBar` / `AppNavyFormAppBar` | `kToolbarHeight` (56) |
| Dashboard navy header | 56 + status inset |
| Dashboard frosted app bar | 56 + status inset |

### 3.5 Safe areas
- Bottom nav wraps content in `SafeArea(top: false)`.
- Sheets add `16dp + MediaQuery.bottom`.
- Auth scaffold respects keyboard insets; on iOS reserves maximum keyboard height to avoid jumping.

---

## 4. Navigation Architecture

### 4.1 Bottom navigation

**Specs**
- White background, top border `ink11` `#EAECF0`, 1px.
- 5 equal `Expanded` tabs (Employee tab hidden without `employee-list` permission).
- Active indicator: 44w × 2h bar, `primary1`, bottom corners radius 23.
- Icon 22, label `captionMd` (11/16).
- Active: `primary1`, weight 600. Inactive: `ink7` `#959EAB`, weight 500.
- Vertical: icon + 4dp gap + label; 6dp top / 8dp bottom padding.
- Content-driven height (never pinned) so large text cannot overflow.

**Tabs**
| Tab | Icon asset | Label |
| --- | --- | --- |
| Dashboard | `dashboard.svg` | Dashboard |
| Report | `report.svg` | Report |
| Employee | `employee.svg` | Employee |
| Pendings | `pending.svg` | Pendings |
| More | `menu.svg` | More |

**Behavior**
- Local tab state in the dashboard shell (ready to migrate to `StatefulShellRoute`).
- Permission-gated tabs are omitted entirely, not disabled.

### 4.2 App bar variants

#### A. White app bar — `EmployeeAppBar`
- Purpose: directory, settings, pushed list screens.
- White fill; optional bottom 1px `ink11` divider (hide when bar matches body bg).
- Center title: `subtitleSmSemiBold` 18/24, `ink1`.
- Leading: close (`close.svg`) or back chevron (`seach_back.svg`), 24dp, `ink1`.
- Actions: filter (with cyan active dot), search, create — 24dp, `ink2`/`ink1`.
- Active filter badge: 13dp white circle + 8dp cyan dot.
- Status bar: dark icons.

#### B. Navy profile bar — `AppProfileAppBar`
- Resting fill `primary8 #002E59`; title/icons white.
- Back (24dp) + centered title + optional edit (24dp).
- Scroll progress 0→1 lerps fill to white90, blurs 32, border appears, icons lerp white→`ink1`.
- Status icons flip at progress 0.5.

#### C. Navy form bar — `AppNavyFormAppBar`
- Same chrome as profile bar; leading is close (X), optional trailing profile icon.
- Used by apply-leave / late / early-exit / manual-entry forms.

#### D. Dashboard navy header — `DashboardNavyAppBar`
- 56dp row, 16dp horizontal.
- Left: org logo (36dp, grey ring `#D6DAE1`, white inner, radius 22%) + org name `subtitleSmSemiBold` + 10dp gaps.
- Right: hexagon avatar 36dp, tappable → profile sheet.
- Frosts on scroll exactly like profile bar.
- Logo fallback: first letter, `calloutSm` w700 `primary1`.

#### E. Organisation app bar / search bar / frosted header
- `AppOrganisationAppBar`, `AppSearchAppBar`, `AppScrollFrostedHeaderChrome`/`Surface` provide the same frosted-scroll behavior and shared system-overlay switching.

### 4.3 Sheets & modals
- Modal bottom sheets use transparent host + custom chrome.
- Standard sheet top radius **13**, handle **35×5** `#D6D6D6` pill, title 18/24 w600 `ink1`, close 24dp, body `#F5F7F9`, bottom 16 + safe area.
- Nested sheets: back on left, optional reset on right, no close X.
- Profile sheet: `isScrollControlled`, enter 280ms `easeOutCubic`, exit 220ms `easeInCubic`, barrier `black54`; heavy avatar/shadow deferred until enter completes.
- In-page overlays (select menus) use `OverlayPortal` anchored to the field width, white card radius 8, shadows `#2B000000`/`#1F000000`, max height 45% of screen.

### 4.4 Routing transitions
- `go_router` navigation with standard Material page transitions.
- No custom hero transitions except the floating profile/identity cards.

---

## 5. Screen Archetypes

### 5.1 Auth — Sign in
- `AuthScaffold`: navy `#00172D` hero over white rounded sheet (top radius 24, min height 428, max width 480).
- Hero: Brickbox logo 194×93 (shrinks to 120×58 when keyboard open).
- Sheet: title `headingMd` 24/30 w700 + subtitle `bodyLg` `ink5` + 28dp gap.
- Fields: floating-label outlined `AppTextField`, 20dp gaps.
- "Remember me": `AppToggleSwitch` + 8dp gap + body text `ink4`.
- Primary pill button 48dp (loading spinner 22dp).
- Footer: inline "Don't have an account? Contact Us" with underlined `primary1` link.
- Keyboard handling: iOS collapses hero first; on iOS compact layout follows field focus, Android follows inset.

### 5.2 Dashboard shell (Admin / Employee)
- Scaffold background navy at top; light sheet with top radius overlays it (`navyOverlap = 126dp`).
- Header: `DashboardNavyAppBar` (org identity + hexagon avatar).
- Summary surface: white card radius 16, frosted/glass underlay at hero seam.
- Content:
  1. Swipeable donut chart carousel (page dots)
  2. Title under chart ("Overall")
  3. 2×3 metric legend (On Time, Late Entry, Absent / On Leave, Day Off, Early Exit)
  4. Section header "Attendance Feed"
  5. Feed cards (`AppCard`) with avatar, name, location, time • relative, punch-method icon, late/early badge
- Pull-to-refresh, section soft-retry, offline banner under the bar.
- Bottom nav.

### 5.3 List / Directory
- White `EmployeeAppBar` with back/filter/search/create.
- Body on `#F0EFF4` or white.
- Rows: avatar 48, name 16 w600, meta 13 `ink5`, status/action trailing.
- Dividers hairline `ink11` or `pendingListDivider`.
- Empty states use a 56×56 SVG illustration + copy + optional retry.

### 5.4 Attendance report
- White app bar + date strip (prev arrow, date with up/down chevrons, next arrow).
- 3-column header: Entry / Exit / Total Hours, `captionLg` `ink7`, 36dp tall, bottom shadow `0 2 3 0 #0C11162E`.
- Row: avatar, name 16 w600, status label colored (e.g. Absent orange).
- Bottom nav persists.

### 5.5 Apply forms (Leave / Late / Early Exit / Manual Entry)
- `AppNavyFormAppBar` + navy hero with floating identity card (hexagon 88w, aspect 33.2/30, white card radius 20, navy bottom radius 30).
- Sticky bottom primary pill button + footer border `#BEBEBE`.
- Fields: mix of `AppTextField`, `AppLabeledFormField`, overlay selects, date/time fields, calendar, leave-type dashed chips, duration pills, upload zone.
- Section cards on white with 16dp padding.
- Calendar: Sunday-first, weekday `#242F3E`, disabled `#B4B9C1`, selected `#00A950`, late `#FF392B`.
- Leave balance bars: orange used / green remaining, 12dp tall, pill radius, white junction border.

### 5.6 Profile (self / employee)
- Navy hero + floating profile card (radius 20) with hexagon avatar (88), name 18 w600, email/office 13 `ink5`.
- Tabs: Fingerprints / RFID — white cards radius 16; selected border `#ABD0F4` 1.5px.
- Action grid 2 columns of `AppActionCard` (radius 16, 28 icon, caption label).
- Details list: `AppDetailRow` label/value 14, divider `#D6DAE1`, placeholder `#858E9B`.
- Edit profile uses labeled fields (label above, white fill, radius 9) and a sticky save footer.

### 5.7 History / Pendings
- Horizontal segmented tabs with animated 3dp underline `primary1`; selected text w600, inactive w500 `ink2`.
- Status chips: icon 16 + label 14 w500, colored (`pending #FF9500`, `approved #009245`, `rejected #FF0000`, `cancelled #6E798B`).
- Approval timeline: center zig-zag line `ink7`, alternating avatars, status circles green/red/pending ring.
- Empty tab: `#F0EFF4` body, centered 12% black copy.
- Pending approval rows: name `#0F1D1F`, date/duration `#6E798B`, dot `#B0B8C3`, divider `#D9DDE3` 73%.

### 5.8 More / Settings
- Body `#F0EFF4`; white profile card (`MoreHeaderSection`) with hexagon 56, name 18 w600, "My Profile" 16 `primary1`.
- Section titles 17/22 w600 `ink1`.
- 2-column action grid (`AppActionCard`).
- Menu list `AppMenuItem`: icon 24 `ink5`, label 16 w500 `ink2`, chevron 24 `ink5`, 16dp horizontal, divider `ink11`.
- Logout row destructive `error1`, no chevron.
- Settings: white grouped list with section headers 16 `ink5` w500, rows 16 w500.

### 5.9 Help & support
- Action cards for call / email / website / privacy / account deletion.
- Uses the same `AppActionCard` / menu patterns and system link launchers.

### 5.10 Splash / offline restore
- Splash background `#00172D`, centered logo, minimum 2s brand hold, light status icons, dark-navy nav bar.
- Offline restore screen keeps session and offers retry; uses standard error view + primary button.

### 5.11 Mobile punch
- Map preview card with rounded corners and overlay controls.
- Press-and-hold circular button with `SweepGradient` progress ring and fingerprint glyph.
- Status header (phone + fingerprint illustration), location/address form, punch photo/documents.
- Uses success/error status colors.

---

## 6. Component Library

> All sizes are design pixels scaled with ScreenUtil. Colors reference `01-COLORS-AND-THEME.md`.

### 6.1 Surfaces

#### `AppCard`
- White fill; default radius `7` (`AppRadius.xs`); optional `16` for summary.
- Shadow: `#000000` 4%, offset `(0,4)`, blur `10`.
- Default padding 12; margins configurable; InkWell ripple clipped to radius.
- Frosted variant: `backdropBlur` > 0 → `BackdropFilter` blur 20, shadow outside clip.
- Optional `underlay` painted behind content (glass gradient).

#### Frosted card
- Fill white (or custom) over `BackdropFilter(blur 20)`.
- Use for hero summary overlays only; keep opaque underlay for scroll performance.

#### White sheet surface
- Bottom sheets: `#F5F7F9`, top radius 13.
- Large panels/auth: white, top radius 24.

### 6.2 Buttons & actions

#### `AppPrimaryButton` (primary CTA)
- Full-width, height **48**, radius **pill 100**.
- Fill: enabled `#004C95`; loading `#98C2EA`; disabled `#72A4D5`.
- Label: 18/24 w600 `ink12`, centered; height factor 1.0.
- Loading: 22dp white spinner, stroke 2.5.
- One per screen; sticky at form bottom.

#### `AppActionCard` (icon + label grid card)
- White, radius **16**, vertical padding 18, horizontal 8.
- Icon 28, gap 10, label `captionLg` 13/18 w500 `ink2` (2 lines max, ellipsis).
- Shadow: card preset.
- 2-column grids with 12dp gap.

#### `AppTabButton` (profile tab)
- White, radius 16, padding 16v/8h.
- Icon 28, gap 8, label `captionLg` 13 w500 `ink2`.
- Unselected: transparent 1.5 border. Selected: `#ABD0F4` 1.5 border. Animated 180ms.

#### `AppCircleIconButton`
- 44×44 tap target, circular ripple, icon 24.
- Enabled `ink1`, disabled `ink8`.

#### `AppLinkText` / `AppInlineLinkText`
- Standalone link: `bodyLg` w500 `ink4`, optional underline.
- Inline: prefix `ink5` w400 + underlined link `primary1` w600.
- Used on auth footer.

#### Text button (dialogs / retry)
- Transparent, label `callout`/`calloutSm` w500–600, color contextual (`primary1` for retry, `ink6` for cancel).

### 6.3 Navigation components

#### `AppBottomNavBar` — see section 4.1.

#### Section header — `AppSectionHeader`
- Title 18/24 w600 `#0F1D1F`, optional trailing widget.
- No underline; sits 12–16dp above content.

#### Menu item — `AppMenuItem`
- Row: icon 24 (tinted; `ink5`, or `error1` destructive) + 12 gap + label 16/22 w500 `ink2` + optional chevron 24 `ink5`.
- Padding 16h / 2v; divider 1px `ink11` inset 16.
- Destructive: red text/icon, no chevron.

#### Tab / segmented control
- Horizontal equal segments; text 16/22 (selected w600 `primary1`, inactive w500 `ink2`).
- Animated underline 3dp `primary1`, 180ms; rounded top corners for middle segments (radius 23).
- Labels use `FittedBox` to avoid ellipsis.

### 6.4 Form controls

#### `AppTextField` (floating-label outlined)
- Height content-based; radius **8**.
- Fill `surface`; border `#D6DAE1`, focused `#004C95` (1px), error `#FF0000`.
- Floating label always visible: `calloutSm` bumped to 18sp, w600, `#3F4855`, notched with surface background; required adds red `*`.
- Value 16/22 w400 `ink1`; hint 16/22 w400 `#959EAB`.
- Content padding 16 horizontal / 14 vertical.
- Prefix/suffix default 36×36 touch targets.
- Error: inline `AppErrorMessage` 6dp below, 11px red with 16dp icon.

#### `AppLabeledFormField` (label above)
- Label `calloutSm` 14/20 w500 `#28303B`, 8dp gap.
- White fill, radius **9**, border `#D6DAE1`, focused primary.
- Value 16/22 w500 `#0F1D1F`; hint `#858E9B`.
- Suffix chevron/calendar right-padded 12.

#### `AppSearchField` (pill search)
- Height 36, pill radius, fill `#F5F6F7`, no border.
- Text 16/22 w400 `ink1`, hint `#959EAB`.
- Cursor `primary1`; suffix icon 36×36.

#### `AppOverlaySelectField`
- Looks like read-only floating-label field with chevron.
- Opens anchored white card (radius 8) with radio options, faint `#D6D6D6` dividers, max height 45% screen.
- Selected radio `#1DB6DA`; unselected `#6F717A` 2px border.

#### Selection controls
- **Radio:** 20dp circle. Selected fill `#1DB6DA`, 1.5px border, 7dp white dot. Unselected transparent, 2px `#6F717A`.
- **Toggle (`AppToggleSwitch`):** 40×24 track, 20dp white knob, 2dp inset, pill; ON `#009245`, OFF `#B0B8C3`; 180ms `easeInOut`; knob shadow `#1A000000`.
- **Leave duration pills:** equal halves, pill, selected `#E8F8FB`, unselected `#F5F6F7`, radio + label 14 w500 `ink1`, 10dp vertical padding, 12 gap.
- **Leave-type chips:** equal-width rows (2 per row default), pill, dashed 1px border (`#D6DAE1` unselected / `#1DB6DA` selected), selected cyan check 18 + 8 gap, label 14 w500 `ink1`; disabled opacity 45%.
- **Gender/status chips:** same language; selected cyan accent + icon.

#### Calendar (`AppCalendar`)
- Sunday-first month grid; weekday letters `#242F3E`.
- Day cells default 36dp; selected circle `#00A950` white text; highlighted/late `#FF392B`; disabled `#B4B9C1`.
- Header with month/year + arrows; optional year jump; min/max dates; multi-select supported.
- Month label can be leading (form sheets) or centered.

#### Date/time fields
- `FormDateField` / `FormTimeField` open bottom sheets (`date_range_picker_bottom_sheet`, `time_picker_bottom_sheet`).
- Use `AppLabeledFormField` visual language with calendar/chevron suffix.

#### Upload (`DocumentUploadSection`)
- Dashed border zone, radius 9, icon 46 (`file_upload.svg`, brand fills), label 16/22 w500.
- Formats hint, max files (default 5), thumbnail grid with remove action.
- Dashed painter: 1px, dash 4 / gap 3.

### 6.5 Feedback components

#### `AppSuccessDialog`
- White dialog radius **17**, inset 40 horizontal / 24 vertical, padding 24/28/24/20.
- Icon 56 (default green check), 16 gap; title 18/24 w700 `ink1`; body 16/22 w400 `#6E798B`; 24 gap.
- "Ok" pill: full width, 44 high, fill `#EAECF0`, label 16 w600 `#004C95`.
- Barrier `black` 45%.

#### `AppConfirmDialog`
- Same dialog shell; title 18 w700 `headingInk`, message 14 w400 `ink4`.
- Two action layouts:
  - `trailingRow`: text Cancel `ink6` + filled confirm rectangle radius 8.
  - `stackedPills`: confirm pill 48 (red by default) + 8 gap + cancel pill 48 `#EAECF0`.
- Used for delete (trailing) and logout (stacked, red).
- Optional confirm-only with `PopScope(canPop: false)`.

#### `AppEditDialog`
- Title + optional subtitle; 1–2 floating-label fields; Close / Save actions.
- Handles keyboard by removing view insets and padding the dialog above the keyboard.
- Focus border `#1DB6DA`.

#### `AppModalBottomSheet`
- Grey `#F5F7F9` body, top radius 13, 5dp top gap, 35×5 handle.
- Title 18/24 w600 `ink1`, centered; absolute close 24dp at right 12; optional leading/trailing controls.
- Optional sticky footer; bottom 16 + safe area.

#### Selection sheet (`AppSelectionBottomSheet`)
- Same chrome; white option card radius 8, shadow `#08000000` (0,5,24,3), max height 45%.
- Single select: radio rows, tap dismisses with value.
- Multi select: checkboxes, Reset, Apply primary button.
- Dividers `#D6D6D6` 50%.

#### Image picker sheet
- Card actions fill `#EAECF0`, handle `#D6D6D6`; Camera / Gallery / Cancel.

#### Profile modal sheet
- Grey sheet + white profile card, large hexagon 88w, account switch cards, My Profile / Logout.
- Account switch: two cards side-by-side, radius 16, selected fill `#E8F8FB` + 1.5 cyan border + radio; unselected white.

#### Connectivity banner
- Height 40, inset 16, radius 4.
- Offline: fill `#FFF6E8`, text `#8A5A12`, no-wifi icon 18 + Retry w700.
- Back online: fill `#BBFFDB`, text `#009245`, wifi icon; auto-hide after 2s.
- Animated height 280ms `easeInOut`.

#### Error / empty states
- `AppErrorView`: icon 28, message 14 `ink5`, hint 11 `ink7`, retry text button `primary1` w600.
- Empty states: 56×56 status SVG + title/body; pending empty uses `#F0EFF4` bg + black 12% text.
- `AppErrorMessage`: 16dp error icon + 11/16 red copy, 4 gap.

#### Loading
- `AppLoadingIndicator` (spinner) sized 22–24; use shimmer for skeleton lists (`shimmer` package).
- Primary button shows inline spinner instead of label.

### 6.6 Data display

#### `AppDonutChart`
- Default diameter 180; track `#F5F6F7`; empty band `#D6DAE1`.
- Hole 44/90; non-featured ring 50/90–82/90; featured slice spans full ring; start angle centers featured at 12 o'clock.
- Center white disc radius 44/90 with shadow `#1A000000` (0,1,28).
- Center value 17/23 w700 `ink1`; label 14 w400 `ink5`; 2dp gap.
- No slice labels; counts live in legend.

#### `AppSemiCircularGauge`
- Design width 276, height half, band thickness 30, tip radius 4.
- Worked `#30B0C7`, expected `#0C4957`; track `#D6DAE1`.
- Rounded tips on worked both ends, expected end only.
- Center value 24/30 w700 `ink1`; label 14 w400 `ink5`.

#### `AppMetricLegend`
- 3 columns × 2 rows for 6 attendance statuses.
- Each entry: 7×31 bar radius 4 + 8 gap + value 17/23 w700 `ink1` over label 14/20 w400 `ink5`.
- Column dividers 1px `ink11`, 30 high, 8 margin.
- Last column right-aligned as a unit for bar alignment.
- Rows gap 16.

#### `AppPageDots`
- Active: 15×7 navy pill `#004C95`.
- Near inactive (distance ≤2): 7×7; far: 4.67×4.67; color `#D5D5DD`.
- 2dp horizontal margin, 200ms animation.

#### `AppApprovalTimeline`
- Center vertical line `#959EAB`, 1px.
- Alternating left/right nodes; avatar 90, status circle 80.
- Approved: `#00A950` disc + white check. Rejected: `#FF0000` + white cross. Pending: white disc + 16dp ring 1.5 `#8F97A2`, white 2px knockout.
- Name 17 w700 `ink1`; department/role 15 w400 `ink5`.

#### `LeaveBalanceList`
- Row: dot 8 + label 14 w500 `ink2` + progress bar + value 14 w500 `ink5`.
- Standard: 12dp bar radius 6, track `#EAECF0`.
- Early exit: green `#009245` track + orange `#FF9500` used pill radius 100, white 1px junction border.
- Legend: 8dp dots + labels 13 `ink5`.

#### Status chip
- Icon 16 + 4 gap + label 14 w500, color per status (`pending #FF9500`, `approved #009245`, `rejected #FF0000`, `cancelled #6E798B`).

#### Detail rows
- `AppDetailRow`: two equal columns, label 14 `ink2`, value 14 w500 `ink2` (or `#858E9B` when unset), 12dp vertical, 1px `#D6DAE1` bottom divider.
- `EmployeeProfileSummaryCard`: white radius 16, avatar 48 + name 16 w600 + email 13 `ink5` + office ID 14 w600; divider `pendingListDivider`; org rows 16 `ink4` label / `ink2` value.

#### List tile families
- Attendance feed: card radius 7, padding 12, avatar 48, name 16 w600, location 13 `ink5`, time meta 12 `ink5` with 4dp dot, method icon 32, late/early label 12 w600 colored.
- Report row: avatar 48, name 16 w600, status 16 colored; entry/exit/total right-aligned.
- Employee/directory row: avatar 48 or icon plate 24, name 16 w600, role 13 `ink5`, trailing actions (call/email circles).

### 6.7 Media & identity

#### `AppAvatar` (circular)
- Default 48; image `BoxFit.cover`; fallback `default_avatar.svg` sized to fit.
- Used in lists, timelines, summaries.

#### `AppHexagonAvatar`
- Rounded hexagon, photo 34×34 inside 30×33.2 hexagon, top offset 3.8/33.2.
- Outer corner 25%, inner 23%; white ring border width `w/16`.
- Default asset already includes hexagon + border + silhouette (do not re-clip).
- Grey photo backdrop `#E4E2DF`.
- Sizes: 36 (app bars), 56 (More header), 88 (floating hero/profile sheet).
- Optional outline-following shadows (spread ignored).

#### `BrickboxLogo`
- SVG; 194×93 default; shrinks to 120×58 when keyboard open.
- White artwork on navy (auth/splash).

#### `DottedDividerWithCircles` (ticket motif)
- Dotted line: 4 dash / 3 gap / 1 high, `#C1C7D1`.
- 20dp punch circles at both ends filled with the sheet background (`#F0EFF4` default), half overhanging (parent must not clip).

### 6.8 Sheets & overlays inventory

| Widget | Purpose | Key specs |
| --- | --- | --- |
| `AppModalBottomSheet` | Base chrome | radius 13, handle 35×5, title 18 w600 |
| `AppSelectionBottomSheet` | Single/multi pick | white card radius 8, shadow 3% |
| `AppImagePickerBottomSheet` | Camera/gallery | `#EAECF0` action cards |
| `ProfileModalBottomSheet` | Account/profile | hexagon 88, account switch, 280/220ms |
| `TimePickerBottomSheet` | Time pick | standard chrome, primary confirm |
| `DateRangePickerBottomSheet` | Date range | calendar + footer |
| `EmployeeApproverBottomSheet` | Approver pick | search + radio list |
| `EmployeeFilterBottomSheet` | List filters | multi-select + reset/apply |

---

## 7. Hero / Floating Card Pattern

Used on profile, apply-leave, apply-late, apply-early-exit, manual-entry, my-dashboard.

```
[App bar]                 navy
[gap 8–12dp]              navy
[hexagon avatar 88w]      top half over navy
[white card radius 20]    begins at avatar centre
   name (18/24 w600)
   email (13/18 ink5)
   office id (14 w600)
[card content]
```

- Navy bottom corners radius **30**.
- Avatar aspect 33.2/30, white ring border, shadow `#000000` 4% (0,12.27,30.67).
- Card shadow `#000000` 8% (0,6,16).
- Gap above avatar interpolates 8→12 by screen height (640→800).
- Navy uses two equal `Expanded`s so the rounded navy ends at the white card midpoint.
- Hero can emit a key to measure scroll and drive frosted app-bar transition.

---

## 8. Data Visualization Rules

1. **Never rely on color alone.** Always pair with label/icon.
2. **Order is fixed** for attendance: Present/On Time, Late Entry, Absent / On Leave, Day Off, Early Exit.
3. **Donut:** featured slice (usually dominant/all) spans full ring; others sit in inner band; center shows total.
4. **Legend values are primary**, labels secondary.
5. **Work-hours gauge:** worked cyan, expected dark teal, remaining grey track; single rounded band.
6. **Status palette** is separate from brand palette; do not recolor.
7. **Empty states** use neutral band `#D6DAE1`, never zero-width slices.
8. **Charts live in white cards** with generous padding; no gridlines or axes.

---

## 9. Iconography & Assets

### 9.1 Style
- Custom SVG line/solid glyphs, 24dp nominal, 1.5–2px stroke feel.
- Colored via `ColorFilter.srcIn` (`AppSvgIcon`) — assets ship with baked fills but are overridden.
- Some assets intentionally keep baked brand colors (punch method icons, upload icon, logo, status illustrations).

### 9.2 Icon sizes
| Context | Size |
| --- | --- |
| App bar actions | 24 |
| Menu rows | 24 |
| Primary action cards | 28 |
| Profile tabs | 28 |
| Bottom nav | 22 |
| Punch method badge | 32 |
| Dialog icon | 56 |
| Empty-state illustration | 56 |
| Inline status/error | 16–18 |

### 9.3 Asset inventory (`assets/svg`)
Navigation (`dashboard`, `report`, `employee`, `pending`, `schedule`, `menu`, `history`), app bar (`appbar_back`, `appbar_edit`, `seach_back`, `search`, `search_close`, `close`, `filter`, `create`), profile (`profile_icon`, `modal_profile`, `hexagon_profile_photo_default`, `default_avatar`, `blood`, `male`, `female`, `others`), attendance (`in_out`, `out_in`, `entry`, `exit`, `time`, `calendar_report`, `calendar_check`, `calendar_close`, `attendance_icon_punch`, `finger_print`, `face_recognition`, `fingerprint`, `rf_id`, `mobile_punch`), actions (`apply_late`, `apply_leave`, `early_exit`, `manual_entry`, `enroll`, `create_user`, `create_rf`, `rf_edit`, `trash`, `edit_profile_camera`, `edit_profile_calendar`, `image_upload`, `upload_gallery`, `upload_photo`, `file_upload`), status/legend (`on_time_legend`, `late_enty_legend`, `absent_legend`, `on_leave_legend`, `off_day_legend`, `approval`, `approval_pending`, `approval_deny`, `approval_leave`, `timeline_check`, `timeline_cross`, `check`, `error`, `no_wifi`, `dialog_warning`), settings (`settings`, `roles`, `department`, `office`, `globe`, `password`, `help_and_support`, `log_out`, `arrow_right_settings`, `arrow_down`), misc (`call`, `email`, `email_two`, `email_third`, `mobile`, `device`, `directory`, `contact_profile`).

Images: logo, avatars, splash, entry/exit scene, current GPS marker, RF card.

---

## 10. Motion & Animation

| Interaction | Duration | Curve |
| --- | --- | --- |
| Toggle / tab / pill selection | 180ms | `easeInOut` |
| Page dots | 200ms | linear/AnimatedContainer |
| Connectivity banner | 280ms | `easeInOut` |
| Profile sheet enter | 280ms | `easeOutCubic` |
| Profile sheet exit | 220ms | `easeInCubic` |
| Frosted header | scroll-driven | `easeInOut` + border `Interval(0.8,1)` |
| Auth logo resize | 200ms | `easeInOut` |
| Shimmer skeletons | package default | – |
| Press-hold ring | continuous | `easeInOut` |

Guidelines:
- No entrance animations on standard route pushes (Material default).
- Animate only state changes the user initiated.
- Keep transitions under 300ms.
- Defer expensive paint (blurred/hexagon content) until sheet enter animation completes.

---

## 11. Accessibility & Interaction

- **Touch targets:** 44dp minimum (`AppCircleIconButton`), 48dp for primary buttons/dialog actions, 48dp icon buttons.
- **Semantic labels:** icon-only controls pass `semanticsLabel`; toggles expose `toggled`.
- **Text scaling:** `minTextAdapt`, `FittedBox` for segmented tabs, flexible layouts, content-driven bottom nav height.
- **Contrast:** see color doc section 22.
- **Focus rings:** outlined fields use `#004C95` (cyan in edit dialogs), 1–1.5px.
- **Error handling:** always message + icon, never color-only; retry affordance on network errors.
- **Motion:** no infinite decorative animation; hold-to-punch ring is functional.
- **Kill-switch:** permission-gated navigation omits tabs rather than disabling them.

---

## 12. Content & Localization

- All strings via `AppLocalizations` (`lib/l10n/arb`); no hardcoded user-facing text.
- Locale-aware date/time via `intl` and `DateTimeFormatter`.
- Tone: sentence case, short labels, action-first buttons ("Sign in", "Apply Leave", "Save").
- Labels are nouns ("Email", "Password"); placeholders are examples ("e.g. joy@brickbox.com").
- RTL-ready layout via `EdgeInsetsDirectional` and alignment directionals in newer widgets.
- Empty/placeholder copy is muted (`ink5`/`ink6`), never hidden.

---

## 13. Responsive & Adaptive Behavior

- Phones: single column, bottom nav, full-width sheets.
- Tablets/iPad: same layout with larger whitespace; forms capped at 480dp; charts/gauge scale with `.w`.
- Landscape: content scrolls; frosted app bars keep scroll-aware chrome.
- Keyboard: auth scaffold collapses hero, form sheets resize, dialogs pad above keyboard (iOS uses reserved inset).
- Large text: `FittedBox` for tab labels, intrinsic heights, no fixed text containers.
- Platform: iOS gets bouncing scroll physics and focus-driven auth layout; Android uses clamping physics and inset-driven layout.

---

## 14. Implementation Conventions

### 14.1 Token usage
```dart
AppColors.primary1        // brand action
AppColors.ink5            // secondary text
AppColors.headingInk      // section titles
AppTypography.subtitleSmSemiBold
AppSpacing.md             // 16.w
AppRadius.md              // 16.r
```

### 14.2 Sizing
- `EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h)`
- `BorderRadius.circular(AppRadius.pill)` for buttons
- `size: 24.w` for icons
- `fontSize` via typography tokens only

### 14.3 Widget composition patterns
- Compose pages from shared widgets; avoid one-off styles.
- Extend `App*` widgets via parameters (`labelStyle`, `backgroundColor`, `borderRadius`) rather than duplicating.
- Keep design constants in `lib/core/theme`; keep feature-specific widgets in `presentation/widgets`.
- Use `AppSvgIcon` for all SVG icons with color overrides.
- Wrap tappables in `Material` + `InkWell` clipped to the surface radius.
- Use `SafeArea(top: false)` in bottom navigation and sheets.

### 14.4 File map
```
lib/core/theme/
  app_colors.dart        # palettes + semantic aliases
  app_typography.dart    # Figtree scale
  app_spacing.dart       # 4/8/12/16/24/32/48 + avatar gap
  app_radius.dart        # 7/8/9/13/16/17/20/24/100
  app_theme.dart         # ThemeData light/dark
  app_system_ui.dart     # status/nav bar styles

lib/shared/widgets/
  app_card.dart          # base surface
  app_primary_button.dart
  app_action_card.dart
  app_tab_button.dart
  app_bottom_nav_bar.dart
  app_section_header.dart
  app_menu_item.dart
  app_detail_row.dart
  app_text_field.dart
  app_labeled_form_field.dart
  app_search_field.dart
  app_overlay_select_field.dart
  app_toggle_switch.dart
  app_calendar.dart
  app_modal_bottom_sheet.dart
  app_selection_bottom_sheet.dart
  app_success_dialog.dart
  app_confirm_dialog.dart
  app_edit_dialog.dart
  app_donut_chart.dart
  app_semi_circular_gauge.dart
  app_metric_legend.dart
  app_page_dots.dart
  app_approval_timeline.dart
  leave_balance_indicator.dart
  app_avatar.dart / app_hexagon_avatar.dart
  app_navy_form_app_bar.dart / app_profile_app_bar.dart
  employee_app_bar.dart
  app_scroll_frosted_header.dart
  auth_scaffold.dart
  offline_banner.dart
  document_upload_section.dart
  leave_type_selector.dart / leave_duration_selector.dart
  dotted_divider_with_circles.dart
  brickbox_logo.dart
  ...
```

---

## 15. Recreating This Design in Another App — Step-by-Step

### Step 1 — Foundations
1. Add **Figtree** (400/500/600/700).
2. Create `colors`, `typography`, `spacing`, `radius` token files from `01-COLORS-AND-THEME.md`.
3. Set up ScreenUtil (`designSize 375×812`, `minTextAdapt`, `splitScreenMode`).
4. Set scaffold background `#F6F6F7`, cards white, primary `#004C95`, secondary `#1DB6DA`.

### Step 2 — Core surfaces
1. Build a base card (white, radius 7/16, shadow 4% (0,4,10), padding 12).
2. Build pill button (48 high, radius 100, `#004C95`, 18 w600 white).
3. Build bottom nav (white, top 1px `#EAECF0`, active 44×2 pill + primary icon/label).
4. Build white app bar (56, centered 18 w600, 24 icons, optional 1px divider).

### Step 3 — Navigation pattern
1. 5-tab shell with permission-gated tabs.
2. Implement scroll-aware frosted header (navy → white90 + blur 32 + late border; icons/status flip at 0.5).
3. Implement navy app bars (profile/form/dashboard) with same frosting behavior.

### Step 4 — Signature dashboard
1. Navy top header with org logo + hexagon avatar.
2. Light sheet with top radius, overlapping navy by ~126dp.
3. Donut chart (track, featured outer ring, inner band, white center disc).
4. 2×3 metric legend with dividers.
5. Attendance feed cards with avatar, name, location, time • relative, method icon, late badge.
6. Page dots and section title.

### Step 5 — Forms
1. Floating-label outlined field (radius 8, label notch, 18sp w600 label).
2. Labeled-above field (radius 9).
3. Pill search, overlay select, toggle, calendar, duration pills, dashed type chips, upload zone.
4. Sticky 48dp primary pill footer with top border.

### Step 6 — Feedback
1. Success dialog (radius 17, icon 56, grey Ok pill).
2. Confirm dialog (trailing vs stacked pills, destructive red).
3. Standard sheet chrome (radius 13, handle, centered title).
4. Offline banner (cream/mint, 40dp, animated).
5. Inline errors (16 icon + red 11px) and empty states (56 illustration).

### Step 7 — Data & identity
1. Donut, semicircular gauge, metric legend, page dots, status chips.
2. Approval timeline.
3. Circular avatar + rounded hexagon avatar.
4. Detail rows and employee summary card.

### Step 8 — Polish
1. Apply motion timings (180–280ms).
2. Add accessibility semantics/touch targets.
3. Add responsive caps (480dp forms, FittedBox tabs).
4. Verify contrast and text scaling.
5. Add frosted/glass only where documented.

---

## 16. Component Token Cheat Sheet

| Element | Size | Radius | Fill | Text |
| --- | --- | --- | --- | --- |
| Primary button | 48h | 100 | `#004C95` | 18/24 w600 `#F6F7F7` |
| Secondary/dialog button | 44–48h | 100 | `#EAECF0` | 16 w600 `#004C95` |
| Card | – | 7/16 | White | – |
| Action card | 18v/8h pad | 16 | White | icon 28 + 13 w500 `#28303B` |
| Tab card | 16v/8h pad | 16 | White | icon 28 + 13 w500 ; border `#ABD0F4` |
| Menu row | 2v/16h pad | – | Transparent | icon 24 + 16 w500 `#28303B` |
| Search field | 36h | 100 | `#F5F6F7` | 16 w400 |
| Text field | – | 8 | `#F6F7F7` | 16 w400; label 18 w600 |
| Labeled field | – | 9 | White | 16 w500; label 14 w500 |
| Toggle | 40×24 | 100 | green/grey | knob 20 |
| Donut | 180 | – | track `#F5F6F7` | value 17 w700 |
| Gauge | 276w | 4 tips | cyan/teal/grey | value 24 w700 |
| Sheet | – | 13 top | `#F5F7F9` | title 18 w600 |
| Success dialog | – | 17 | White | title 18 w700 |
| Bottom nav | content | – | White | icon 22 + 11/16 |
| App bar | 56 | – | White/navy | 18 w600 |
| Hexagon avatar | 36/56/88 | – | Photo/ring | – |
| Status chip | – | – | – | icon 16 + 14 w500 |

---

## 17. Do / Don't Summary

**Do**
- Use navy only for hero/app-bar chrome and splash.
- Keep one filled primary action per screen.
- Use cards on `#F6F6F7`/`#F0EFF4` with the 4% shadow.
- Preserve the attendance status palette exactly.
- Use 16dp page insets and 12dp gaps.
- Use pill buttons and rounded cards; no sharp corners.
- Frost headers on scroll, not statically translucent.
- Pair status colors with text/icons.

**Don't**
- Don't use gradients for backgrounds or buttons.
- Don't use pure black or pure white text on colored fills except documented `ink12`.
- Don't invent new radii; use the scale.
- Don't put more than one primary button in a view.
- Don't use status colors as general accents.
- Don't animate route pushes with custom fades.
- Don't hardcode spacing/sizes in feature code.

---

## 18. Quick Recreation Checklist

- [ ] Figtree loaded with 400/500/600/700
- [ ] 375×812 ScreenUtil configured
- [ ] Color + type + spacing + radius tokens ported
- [ ] Base card + primary pill + bottom nav + white app bar
- [ ] Frosted scroll header (navy → white90, blur 32, late border)
- [ ] Navy dashboard header (logo + hexagon avatar)
- [ ] Rounded light sheet overlap + donut + legend + feed
- [ ] Floating-label and labeled-above form fields
- [ ] Toggle, search, overlay select, calendar, chips/pills, upload
- [ ] Confirm/success dialogs + standard sheet chrome
- [ ] Offline banner + inline errors + empty states
- [ ] Donut, gauge, page dots, status chips, approval timeline
- [ ] Circular + hexagon avatars
- [ ] Motion timing and accessibility pass
- [ ] Responsive caps and large-text handling
