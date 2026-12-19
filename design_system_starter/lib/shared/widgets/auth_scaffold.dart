import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/theme/app_colors.dart';

/// Auth-screen shell: navy hero over a white bottom sheet.
///
/// Handles keyboard insets by letting the hero [Expanded] collapse first so
/// the form sheet stays reachable; anything still overflowing scrolls.
class AuthScaffold extends StatefulWidget {
  const AuthScaffold({
    super.key,
    required this.hero,
    required this.sheet,
    this.sheetMinHeight,
    this.backgroundColor = AppColors.primary10,
    this.sheetColor = AppColors.surface,
    this.sheetTopRadius,
    this.keyboardOpen,
  });

  final Widget hero;
  final Widget sheet;
  final double? sheetMinHeight;
  final Color backgroundColor;
  final Color sheetColor;
  final double? sheetTopRadius;

  /// Overrides keyboard detection for the compact (keyboard-open) layout.
  ///
  /// When null, the keyboard is considered open once the bottom view inset is
  /// non-zero. iOS animates that inset over several frames (and can briefly
  /// report zero when switching between fields with different keyboards), so
  /// callers may pass a focus-derived value to avoid layout jumps.
  final bool? keyboardOpen;

  @override
  State<AuthScaffold> createState() => _AuthScaffoldState();
}

class _AuthScaffoldState extends State<AuthScaffold> {
  /// Keyboard space reserved on iOS.
  ///
  /// While the keyboard is open this never shrinks: moving between fields with
  /// different keyboards (email → secure password with the autofill bar)
  /// changes the keyboard height, which would otherwise slide the bottom-
  /// anchored sheet. It follows the real inset again once the keyboard closes.
  double _reservedKeyboardInset = 0;

  @override
  Widget build(BuildContext context) {
    final radius = widget.sheetTopRadius ?? 24.r;
    final minSheet = widget.sheetMinHeight ?? 428.h;
    // Only the keyboard inset is watched (as before); the full MediaQuery is
    // read in the iOS-only branch below.
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final isKeyboardOpen = widget.keyboardOpen ?? keyboardInset > 0;
    final isIOS = Theme.of(context).platform == TargetPlatform.iOS;

    if (isIOS && isKeyboardOpen) {
      _reservedKeyboardInset = math.max(_reservedKeyboardInset, keyboardInset);
    } else {
      _reservedKeyboardInset = keyboardInset;
    }

    final content = LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          // iOS: native bounce (only when content overflows). Android keeps
          // its existing clamping physics. The keyboard is not dismissed on
          // drag, so scrolling keeps the focused field and the keyboard open.
          physics: isIOS
              ? const BouncingScrollPhysics()
              : const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: Column(
                children: [
                  Expanded(child: Center(child: widget.hero)),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: isKeyboardOpen ? 0 : minSheet,
                        maxWidth: 480.w,
                      ),
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: widget.sheetColor,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(radius),
                          ),
                        ),
                        child: SafeArea(top: false, child: widget.sheet),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    return Scaffold(
      backgroundColor: widget.backgroundColor,
      // iOS reserves the keyboard space itself (see [_reservedKeyboardInset]).
      resizeToAvoidBottomInset: !isIOS,
      body: SafeArea(
        bottom: false,
        child: isIOS
            ? Column(
                children: [
                  Expanded(
                    // The inset is handled by the reserved space below, so
                    // hide it from descendants (as Scaffold would) to stop
                    // text fields scrolling for the keyboard a second time.
                    child: MediaQuery(
                      data: MediaQuery.of(context).copyWith(
                        viewInsets: MediaQuery.viewInsetsOf(
                          context,
                        ).copyWith(bottom: 0),
                      ),
                      child: content,
                    ),
                  ),
                  if (_reservedKeyboardInset > 0)
                    SizedBox(
                      height: _reservedKeyboardInset,
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: 480.w),
                          child: SizedBox.expand(
                            child: ColoredBox(color: widget.sheetColor),
                          ),
                        ),
                      ),
                    ),
                ],
              )
            : content,
      ),
    );
  }
}
