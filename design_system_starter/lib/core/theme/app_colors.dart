import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Neutral / Gray
  static const Color gray25 = Color(0xFFF6F6F7);
  static const Color gray50 = Color(0xFFF5F6F7);
  static const Color gray100 = Color(0xFFEAECF0);
  static const Color gray200 = Color(0xFFD6DAE1);
  static const Color gray300 = Color(0xFFC1C7D1);
  static const Color gray400 = Color(0xFFADB5C2);
  static const Color gray500 = Color(0xFF98A2B3);
  static const Color gray600 = Color(0xFF8E99AA);
  static const Color gray700 = Color(0xFF808B9C);
  static const Color gray800 = Color(0xFF758195);

  // Typography & Icons
  static const Color ink1 = Color(0xFF0C1116);
  static const Color ink2 = Color(0xFF28303B);
  static const Color ink3 = Color(0xFF3B434D);
  static const Color ink4 = Color(0xFF3F4855);
  static const Color ink5 = Color(0xFF6E798B);
  static const Color ink6 = Color(0xFF858E9B);
  static const Color ink7 = Color(0xFF959EAB);
  static const Color ink8 = Color(0xFF9AA3B2);
  static const Color ink9 = Color(0xFFB0BBC3);
  static const Color ink10 = Color(0xFFD6DAE1);
  static const Color ink11 = Color(0xFFEAECF0);
  static const Color ink12 = Color(0xFFF6F7F7);

  // Primary
  static const Color primary1 = Color(0xFF004C95);
  static const Color primary2 = Color(0xFFBEDFFF);
  static const Color primary3 = Color(0xFFABD0F4);
  static const Color primary4 = Color(0xFF98C2EA);
  static const Color primary5 = Color(0xFF72A4D5);
  static const Color primary6 = Color(0xFF4C87BF);
  static const Color primary7 = Color(0xFF003D77);
  static const Color primary8 = Color(0xFF002E59);
  static const Color primary9 = Color(0xFF001E3C);
  static const Color primary10 = Color(0xFF00172D);

  // Secondary
  static const Color secondary1 = Color(0xFF1DB6DA);
  static const Color secondary2 = Color(0xFFE8F8FB);
  static const Color secondary3 = Color(0xFFD2F0F8);
  static const Color secondary4 = Color(0xFFBBE9F4);
  static const Color secondary5 = Color(0xFF4AC5E1);
  static const Color secondary6 = Color(0xFF1792AE);
  static const Color secondary7 = Color(0xFF116D83);
  static const Color secondary8 = Color(0xFF0C4957);
  static const Color secondary9 = Color(0xFF093741);
  static const Color secondary10 = Color(0xFF06242C);

  // Success
  static const Color success1 = Color(0xFF009245);
  static const Color success2 = Color(0xFFBBFFDB);
  static const Color success3 = Color(0xFFA8F4CC);
  static const Color success4 = Color(0xFF007537);
  static const Color success5 = Color(0xFF005829);
  static const Color success6 = Color(0xFF003A1C);
  static const Color success7 = Color(0xFF002C15);
  static const Color success8 = Color(0xFF001D0E);

  // Error / Alerts
  static const Color error1 = Color(0xFFFF0000);
  static const Color error2 = Color(0xFFFFE5E5);
  static const Color error3 = Color(0xFFFFCCCC);
  static const Color error4 = Color(0xFFFFB2B2);
  static const Color error5 = Color(0xFFCC0000);
  static const Color error6 = Color(0xFF950801);
  static const Color error7 = Color(0xFF990000);
  static const Color error8 = Color(0xFF660000);
  static const Color error9 = Color(0xFF4D0000);
  static const Color error10 = Color(0xFF330000);

  // Gray / Background
  static const Color grayBackground1 = Color(0xFF374252);

  /// Backdrop behind a populated search result list, so the white result cards
  /// read as raised against the page.
  static const Color searchResultsBackground = Color(0xFFF0EFF4);

  // Attendance status
  //
  // Taken from the dashboard frame (Figma node 2024:12619). These sit outside
  // the core ramps above because the design uses iOS system hues for the
  // attendance breakdown rather than the Brickbox palette.
  //
  // The frame draws the "Present" arc in [statusPresent] but its legend bar in
  // [statusPresentIndicator] — two different greens in the same card. Both are
  // kept as designed; confirm with the designer before unifying them.
  static const Color statusPresent = Color(0xFF00A950);
  static const Color statusPresentIndicator = success1;
  static const Color statusLateEntry = Color(0xFFFF392B);
  static const Color statusEarlyExit = Color(0xFFBA47FF);
  static const Color statusAbsent = Color(0xFFFF9500);
  static const Color statusOnLeave = Color(0xFF5856D6);

  /// Day Off legend / chart (`#C2976A`).
  static const Color statusOffDay = Color(0xFFC2976A);

  /// Unfilled track behind the donut chart's segments.
  static const Color chartTrack = gray50;

  /// Empty-summary donut fill when every segment is zero (`#D6DAE1`).
  static const Color chartEmptyFill = ink10;

  /// Dot that separates the punch time from its relative label in feed tiles.
  static const Color feedMetaSeparator = Color(0xFFB0B8C3);

  /// Section headings on the dashboard.
  static const Color headingInk = Color(0xFF0F1D1F);

  /// Pending approval list item divider (`#D9DDE3` @ ~73%).
  static const Color pendingListDivider = Color(0xBAD9DDE3);

  /// Bottom border on the scrolled (white) dashboard app bar (`#D9DDE3` @ ~73%).
  static const Color dashboardAppBarBorder = Color(0xBAD9DDE3);

  /// Frosted scroll-aware app bar fill: solid `#FFFFFF` at 75% opacity so
  /// the backdrop blur reads through more clearly.
  static Color get appBarFrostedBackground =>
      Colors.white.withValues(alpha: 0.9);

  /// Dot between date range and duration on pending rows (`#B0B8C3`).
  static const Color pendingMetaSeparator = feedMetaSeparator;

  /// Pending request employee name (`#0F1D1F`).
  static const Color pendingNameText = headingInk;

  /// Pending request date / duration text (`#6E798B`).
  static const Color pendingDateText = ink5;

  /// Empty pending-tab body background (`#F0EFF4`).
  static const Color pendingEmptyBackground = searchResultsBackground;

  /// Empty pending-tab placeholder text (`#000000` @ 12%).
  static const Color pendingEmptyText = Color(0x1F000000);

  /// Navy hero behind the floating profile card (Figma profile header).
  static const Color profileHeaderBackground = primary8;

  /// Selected Fingerprints / RFID tab border.
  static const Color profileTabSelectedBorder = primary3;

  /// Border color for profile detail rows.
  static const Color profileDetailBorder = Color(0xFFD6DAE1);

  /// Placeholder copy when a profile field has no value ("Not set").
  static const Color notSetText = ink6;

  /// Edit-profile form field outline (`#D6DAE1`).
  static const Color editFieldBorder = gray200;

  /// Edit-profile field / detail value text (`#0F1D1F`).
  static const Color editFieldValue = headingInk;

  /// Edit-profile field / detail label text (`#28303B`).
  static const Color editFieldLabel = ink2;

  /// Edit-profile sticky footer top border (`#BEBEBE`).
  static const Color editProfileFooterBorder = Color(0xFFBEBEBE);

  /// Focused border on edit dialog text fields (`#1DB6DA`).
  static const Color editDialogFocusBorder = secondary1;

  /// Selection bottom-sheet page background (`#F5F7F9`).
  static const Color selectionSheetBackground = Color(0xFFF5F7F9);

  /// Divider between selection options (`#D6D6D6` @ 50%).
  static const Color selectionItemDivider = Color(0x80D6D6D6);

  /// Soft shadow under the selection options card (`#000000` @ 3%).
  static const Color selectionListShadow = Color(0x08000000);

  /// Selected radio fill on selection sheets (`#1DB6DA`).
  static const Color selectionRadioSelected = secondary1;

  /// Unselected radio border on leave-duration / selection UIs (`#6F717A`).
  static const Color selectionRadioUnselectedBorder = Color(0xFF6F717A);

  /// Image-picker action card background (`#EAECF0`).
  static const Color imagePickerActionBackground = gray100;

  /// Image-picker sheet drag handle (`#D6D6D6`).
  static const Color imagePickerHandle = Color(0xFFD6D6D6);

  // Calendar / apply-late
  /// Weekday letter row on month calendars (`#242F3E`).
  static const Color calendarWeekday = Color(0xFF242F3E);

  /// Outside-month / disabled calendar day numbers (`#B4B9C1`).
  static const Color calendarDisabledDay = Color(0xFFB4B9C1);

  /// User-selected day fill on calendars (`#00A950`).
  static const Color calendarSelectedDay = statusPresent;

  /// Late-entry / already-marked day fill on calendars (`#FF392B`).
  static const Color calendarLateDay = statusLateEntry;

  /// Success dialog body copy (`#697483`).
  static const Color successDialogBody = Color(0xFF697483);

  /// Success dialog primary action background (`#EAECF0`).
  static const Color successDialogButtonBackground = gray100;

  /// Destructive confirm actions (delete / logout) — Figma alert red.
  static const Color destructiveAction = statusLateEntry;

  /// Logout dialog secondary (Cancel) pill fill (`#EAECF0`).
  static const Color logoutCancelButtonBackground = gray100;

  // Leave balance (early-exit stacked bars)
  /// Used portion of leave-balance bars (`#FF9500`).
  static const Color leaveUsed = Color(0xFFFF9500);

  /// Remaining portion of leave-balance bars (`#009245`).
  static const Color leaveRemaining = success1;

  /// Approved status circle fill on approval timelines (`#00A950`).
  static const Color timelineSuccess = Color(0xFF00A950);

  /// Pending status circle stroke on approval timelines (`#8F97A2`).
  static const Color timelinePendingBorder = Color(0xFF8F97A2);

  // Semantic aliases (light)
  static const Color primary = primary1;
  static const Color secondary = secondary1;
  static const Color success = success1;
  static const Color error = error1;
  static const Color textPrimary = ink1;
  static const Color textSecondary = ink5;
  static const Color background = gray25;
  static const Color surface = ink12;
  static const Color divider = gray200;
  static const Color reportDateFilterBorder = Color(0xBAD9DDE3);
  static const Color reportDateIconColor = Color(0xFF3A3A3F);
  static const Color reportListDivider = Color(0xFFF0EFF4);
  static const Color reportDayIconBg = Color(0xFFEAECF0);
  static const Color reportDetailsBackIconColor = Color(0xFF0F1D1F);

  // TODO: dark mode tokens
  static const Color darkPrimary = primary8;
  static const Color darkSecondary = secondary8;
  static const Color darkSuccess = success6;
  static const Color darkError = error8;
  static const Color darkTextPrimary = ink12;
  static const Color darkTextSecondary = ink8;
  static const Color darkBackground = primary10;
  static const Color darkSurface = grayBackground1;
  static const Color darkDivider = gray800;
}
