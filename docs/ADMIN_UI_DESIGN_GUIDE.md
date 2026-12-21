# Admin UI Design Guide

This guide documents the current admin UI system used by the redesigned **Students**, **Fees**, **Expenses**, **Questions**, **Leave**, **Attendance**, **Routines**, **Results**, **Notices**, **Classes**, **Exams**, and **Student Profile** screens.

Follow this guide when building a new admin screen or updating an old one so spacing, navigation, filters, actions, cards, states, and files stay consistent.

## 1. Core visual rules

### Use theme tokens and ScreenUtil

- Use `AppColors` helpers instead of hard-coded colors:
  - `AppColors.pageOf(context)` for page background
  - `AppColors.surfaceOf(context)` for cards, sheets, fields
  - `AppColors.inkOf(context)` for primary text
  - `AppColors.mutedOf(context)` for secondary text
  - `AppColors.borderOf(context)` for subtle borders and dividers
  - `AppColors.primary` / `AppColors.onPrimary` for primary actions
  - `AppColors.lightSage` / `AppColors.borderDark` for icon containers
  - `AppColors.error`, warning helpers for destructive/warning states
- Use `flutter_screenutil` for all dimensions:
  - width: `.w`
  - height: `.h`
  - font size: `.sp`
  - radius: `.r`
- Use `AppRadius` tokens where a shared widget expects them.
- Use `AppColors.surfaceOf(context)` + `AppColors.borderOf(context)` cards instead of flat white containers.
- Avoid fixed heights for text rows, chips, and buttons when Bengali text can grow. Let intrinsic height work.

### Fonts and line height

- Page title: `22.sp`, `w700`, height around `1.25`, letter spacing slightly negative.
- Section title (`AppSectionHeader`): muted `14.sp`, `w600`.
- Body: `13.sp` to `14.sp`, height `1.25` to `1.3`.
- Caption/metadata: `12.sp`, muted color.
- Never use `StrutStyle(height: 1, forceStrutHeight: true)` on labels or chips. Bengali glyphs get clipped.
- For long localized labels, use full-width buttons or allow two lines. Do not squeeze two long buttons into one row.

## 2. Screen anatomy

Every admin list screen should follow this order:

1. **CustomAppBar**
   - Title
   - Optional subtitle
   - Circular hamburger on top-level shell tabs
   - Circular icon actions on the right
2. **Collapsible search bar** (only when the AppBar search icon is active)
3. **Optional summary strip** (totals, counters)
4. **Body**
   - Loading: `LoadingShimmer`
   - Error: `ErrorState` with retry
   - Empty: `EmptyState`
   - Content: `AppRefreshable` + `ListView`/`Column`
5. **Circular FAB** for one primary create action
6. **Bottom sheet** for filters or secondary forms

### Scroll padding

- Standard list padding: `EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 32.h)`.
- If the screen has a FAB: bottom padding must be at least `96.h` so cards are not hidden.
- Top-level page content starts `4.h` to `8.h` below the AppBar.

## 3. AppBar patterns

Use `CustomAppBar` from `lib/shared/widgets/custom_appbar.dart`.

### Top-level shell tab (hamburger instead of back)

```dart
CustomAppBar(
  title: l10n.translate('admin_students'),
  subtitle: l10n.translate('admin_students_subtitle'),
  showBackButton: false,
  leading: AdminDrawerScope.maybeOf(context) == null
      ? null
      : const AdminMenuButton(),
  actions: [
    AppBarCircleButton(
      key: const ValueKey('admin_students_search_button'),
      icon: _showSearch ? Icons.close_rounded : Icons.search_rounded,
      tooltip: l10n.translate('admin_search'),
      onTap: _toggleSearch,
    ),
    AdminFilterButton(
      key: const ValueKey('admin_students_filter_button'),
      tooltip: l10n.translate('admin_filters'),
      active: hasActiveFilters,
      onTap: _openFilters,
    ),
  ],
)
```

### Pushed screen or detail screen

```dart
CustomAppBar(
  title: l10n.translate('admin_student_profile'),
  subtitle: studentName,
  actions: [
    if (canEdit)
      AppBarCircleButton(
        icon: Icons.edit_outlined,
        tooltip: l10n.translate('admin_edit_student'),
        onTap: () => _edit(student),
      ),
  ],
)
```

Rules:

- Use `AppBarCircleButton` for all AppBar actions. Do not put plain `IconButton` add/edit actions in the AppBar.
- Use `AdminFilterButton` for filter sheets. It shows a primary dot when `active: true`.
- `CustomAppBar` already inserts an `8.w` gap between actions. Do not add manual gaps inside `actions`.
- Search and filter icons must be separate AppBar actions.
- Keep the AppBar title short; put the entity name in `subtitle`.

## 4. Shared admin list widgets

Import:

```dart
import '../widgets/admin_list_ui.dart';
```

File: `lib/features/admin/presentation/widgets/admin_list_ui.dart`.

### `AdminCircularFab`

```dart
AdminCircularFab(
  key: const ValueKey('admin_classes_add_button'),
  tooltip: l10n.translate('admin_new_class'),
  onPressed: _createClass,
)
```

- Always circular, bottom-right, `+` icon by default.
- One primary create action per screen.
- Show only when the user has create permission.
- Pair with list bottom padding `96.h`.

### `AdminCollapsibleSearch`

```dart
AdminCollapsibleSearch(
  visible: _showSearch && supportsSearch,
  controller: _searchController,
  focusNode: _searchFocus,
  hintText: l10n.translate('admin_search_students'),
  onChanged: _onSearchChanged,
  isBusy: provider.isLoading,
)
```

- Search is hidden by default. The AppBar search icon toggles it.
- Use a `FocusNode` and request focus after showing.
- Animate show/hide with the built-in `AnimatedSize`.
- The icon switches between `Icons.search_rounded` and `Icons.close_rounded`.
- Hide/collapse search when switching to a section that does not support search.

### `AdminFilterButton`

```dart
AdminFilterButton(
  key: const ValueKey('admin_fees_filter_button'),
  tooltip: l10n.translate('admin_filters'),
  active: hasActiveFilters,
  onTap: () => _openFilters(l10n),
)
```

- `active: true` shows the small primary dot.
- Use it whenever a screen has a filter/section bottom sheet.

### `showAdminFilterSheet`

```dart
final result = await showAdminFilterSheet<MyFilterResult>(
  context: context,
  builder: (_) => MyFilterSheet(initial: currentFilter),
);
```

It uses the standard rounded top sheet (`24.r`), surface color, and scroll-controlled layout.

### `AdminFilterSheetFrame`

Use this as the shell for every filter bottom sheet:

```dart
AdminFilterSheetFrame(
  title: l10n.translate('admin_filters'),
  subtitle: currentSectionLabel,
  onClear: hasDraftFilters
      ? () => setState(() {
          _status = null;
          _classId = null;
        })
      : null,
  onApply: () => Navigator.of(context).pop(
    MyFilterResult(status: _status, classId: _classId),
  ),
  children: [
    AdminFilterSectionLabel(l10n.translate('admin_filter_section')),
    SizedBox(height: 8.h),
    AdminFilterChipWrap(
      children: [
        AdminFilterChipOption(
          key: const ValueKey('admin_filters_section_students'),
          label: l10n.translate('students'),
          selected: _section == 'students',
          onTap: () => setState(() => _section = 'students'),
        ),
      ],
    ),
    SizedBox(height: 18.h),
    AdminFilterSectionLabel(l10n.translate('admin_status')),
    SizedBox(height: 8.h),
    AppSurfaceDropdown<String>(
      value: _status ?? '',
      hint: l10n.translate('admin_all_status'),
      items: [/* ... */],
      onChanged: (value) => setState(() => _status = value),
    ),
  ],
)
```

Filter sheet rules:

- Keep draft filter values in the sheet's own `State`.
- Do not call providers for every chip tap. Return one result on **Apply**.
- **Clear** resets draft values without closing the sheet.
- Stack **Clear** and **Apply** full-width. Never place long Bengali/English labels side-by-side.
- Use `AdminFilterSectionLabel` for headings (`Section`, `Status`, `Class`, etc.).
- Use `AdminFilterChipWrap` + `AdminFilterChipOption` for compact chip groups.
- Use `AppSurfaceDropdown` for long option lists.
- Include active section + all filters that used to be inline chip rows/dropdowns.

### `AdminFilterSectionLabel` / `AdminFilterChipWrap` / `AdminFilterChipOption`

Use these inside filter sheets for consistent typography and wrapping. Outside sheets, reuse `AppFilterChip` / `AppFilterChipRow` only when filters must remain inline (rare).

## 5. Standard list screen skeleton

```dart
class AdminExampleScreen extends StatefulWidget {
  final AdminSession session;
  const AdminExampleScreen({super.key, required this.session});

  @override
  State<AdminExampleScreen> createState() => _AdminExampleScreenState();
}

class _AdminExampleScreenState extends State<AdminExampleScreen> {
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  bool _showSearch = false;
  bool _loading = true;
  String? _error;
  List<Item> _items = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    final next = !_showSearch;
    setState(() => _showSearch = next);
    if (!next) {
      FocusScope.of(context).unfocus();
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocus.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canCreate = /* permission check */ true;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      floatingActionButton: canCreate
          ? AdminCircularFab(
              key: const ValueKey('admin_example_add_button'),
              tooltip: l10n.translate('admin_add_example'),
              onPressed: _openCreate,
            )
          : null,
      body: Column(
        children: [
          CustomAppBar(
            title: l10n.translate('admin_examples'),
            subtitle: l10n.translate('admin_examples_subtitle'),
            actions: [
              AppBarCircleButton(
                key: const ValueKey('admin_example_search_button'),
                icon: _showSearch
                    ? Icons.close_rounded
                    : Icons.search_rounded,
                tooltip: l10n.translate('admin_search'),
                onTap: _toggleSearch,
              ),
              AdminFilterButton(
                key: const ValueKey('admin_example_filter_button'),
                tooltip: l10n.translate('admin_filters'),
                active: _hasActiveFilters,
                onTap: _openFilters,
              ),
            ],
          ),
          AdminCollapsibleSearch(
            visible: _showSearch,
            controller: _search,
            focusNode: _searchFocus,
            hintText: l10n.translate('admin_search_examples'),
            onChanged: _onSearchChanged,
          ),
          Expanded(
            child: AdminAsyncBody(
              loading: _loading,
              hasData: _items.isNotEmpty,
              forbidden: false,
              error: _error,
              empty: _items.isNotEmpty,
              emptyMessage: l10n.translate('admin_no_examples'),
              emptyIcon: Icons.category_outlined,
              onRetry: _load,
              child: AppRefreshable(
                onRefresh: _load,
                child: ListView(
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 96.h),
                  children: [
                    AppGroupedCard(
                      children: [
                        for (final item in _items)
                          AppListRow(
                            icon: Icons.category_outlined,
                            title: item.title,
                            subtitle: item.subtitle,
                            onTap: () => _openDetail(item),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

## 6. Lists and cards

- Use `AppGroupedCard` + `AppListRow` for grouped lists. Keep card UI consistent across screens.
- Use `AppSectionHeader` before a card group or action grid.
- Use `AppStatusChip` for short status labels.
- Avoid building custom row cards unless the item is genuinely different (for example summary/tile widgets).
- Use `AppRefreshable` on every list.
- Use `AdminAsyncBody` or explicit `LoadingShimmer` / `ErrorState` / `EmptyState` for loading/error/empty states.
- List separators: `10.h` between standalone cards, `8.h` to `12.h` between sections.

## 7. FAB and action placement

- **Primary create action**: circular FAB at bottom-right (`AdminCircularFab`).
- **Edit**: AppBar circular icon.
- **Filter**: AppBar `AdminFilterButton`.
- **Search**: AppBar `AppBarCircleButton` toggling collapsible search.
- **Secondary navigation actions**: 2-column shortcut tile grid (see Student Profile) or grouped `AppListRow` cards.
- Never stack 5+ full-width outlined buttons on a detail/profile screen.
- One full-width primary `CustomButton` is fine inside a form or at the bottom of a bottom sheet.
- Avoid a full-width create button when a FAB already exists for the same action.

## 8. Profile / detail screen pattern

Use the Student Profile screen as reference:

1. AppBar with title, optional subtitle, edit icon.
2. Rounded header card:
   - avatar/icon
   - name
   - status chip
   - key metadata (class/roll/session)
   - surface background + border + `20.r` radius
3. Subtle inline hint row if needed (no heavy colored banner unless important).
4. `AppSectionHeader` + 2-column shortcut tile grid.
   - icon container `36.w`, radius `11.r`
   - label `13.sp`, `w600`, max 2 lines
   - destructive tile uses error tint/border
   - keep widget keys on the tile itself so tests and navigation remain stable
5. Detail cards split into logical groups:
   - `AppSectionHeader` + `AppGroupedCard` + `AppListRow`
   - avoid one giant mixed card

## 9. Forms and bottom sheets

- Forms should use `AdminFormCard` or existing form widgets.
- Keep one clear primary submit button, full width.
- Bottom sheets use surface background, rounded top corners, and scroll control when keyboard may appear.
- Destructive confirmation should use `AnimatedDialog` with warning icon and destructive color.
- Do not leave previous inline filter dropdowns/chips above a list after adding a filter sheet.

## 10. Permissions and states

- Check permissions with `AdminAccessPolicy` / access helpers before showing create/edit/filter actions.
- View-only users must not see FABs, edit icons, or submit actions.
- Show `EmptyState` for empty data and `ErrorState` with retry for failures.
- Show inline `AdminInlineBanner` for non-blocking errors while keeping existing data visible.
- Use `LoadingShimmer` for initial loading; keep existing content while refreshing when possible.

## 11. Localization

- Add every new user-facing string to both `en` and `bn` maps in:
  `lib/shared/localization/app_localizations.dart`.
- Use `l10n.translate('key')` in widgets.
- Prefer reusing existing keys (`admin_filters`, `admin_apply_filters`, `admin_clear_filters`, `admin_filter_section`, `admin_status`, `admin_search`, etc.).
- Test long Bengali labels; never force a single tightly-clipped button width.

## 12. Keys and testability

Use stable `ValueKey` names:

- Search action: `admin_<screen>_search_button`
- Filter action: `admin_<screen>_filter_button`
- Create FAB: `admin_<screen>_add_button`
- Filter section chip: `admin_<screen>_filter_section_<id>` or `admin_<screen>_filter_<id>`
- Filter value chip: `admin_<screen>_filter_<field>_<value>`
- Important navigation tiles: `admin_<entity>_<action>`

Add widget tests for:

- Search toggle shows/hides the search bar.
- Filter sheet opens, applies, and clears values.
- Create FAB appears only with permission.
- Lists render with small widths (`375`–`390`) without overflow.
- Existing navigation keys and tooltips still work.

## 13. Checklist before finishing a screen

- [ ] Uses `CustomAppBar` with correct leading (hamburger for shell tabs, back for pushed screens).
- [ ] No plain `IconButton` in AppBar; uses `AppBarCircleButton` / `AdminFilterButton`.
- [ ] Search is hidden by default behind an AppBar search icon.
- [ ] Filters are in a `AdminFilterSheetFrame` bottom sheet, not inline chip/dropdown rows.
- [ ] Bottom sheet has draft state, full-width Apply, and conditional full-width Clear.
- [ ] Primary create action uses `AdminCircularFab` and respects permissions.
- [ ] Lists use `AppGroupedCard` / `AppListRow` and have `96.h` bottom padding with a FAB.
- [ ] Loading, empty, error, and refresh states are handled.
- [ ] Detail/profile screens use a header card, shortcut tile grid, and split grouped cards.
- [ ] New strings exist in both `en` and `bn`.
- [ ] No forced line-height clipping; Bengali labels are readable.
- [ ] Stable widget keys are present for tests.
- [ ] `dart format` applied to changed Dart files.
- [ ] `flutter analyze` run on changed files.
- [ ] Related tests run under `test/features/admin/`.
