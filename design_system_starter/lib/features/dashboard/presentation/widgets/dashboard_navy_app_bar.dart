import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/logo_url.dart';
import '../../../../shared/widgets/app_hexagon_avatar.dart';
import '../../../../shared/widgets/app_scroll_frosted_header.dart';

/// Fixed header row for the admin dashboard.
///
/// Organisation logo + name on the left; hexagonal profile avatar on the right.
/// [scrollProgress] blends navy → frosted white as the rounded sheet reaches
/// the bar (0 = navy, 1 = frosted).
class DashboardNavyAppBar extends StatelessWidget {
  const DashboardNavyAppBar({
    super.key,
    required this.organisationName,
    this.logoUrl,
    this.avatarUrl,
    this.onAvatarTap,
    this.avatarSemanticsLabel,
    this.scrollProgress = 0,
    this.topInset = 0,
  });

  final String organisationName;
  final String? logoUrl;
  final String? avatarUrl;
  final VoidCallback? onAvatarTap;
  final String? avatarSemanticsLabel;

  /// 0 = navy (resting), 1 = frosted (sheet at app bar). Clamped internally.
  final double scrollProgress;

  /// Status-bar padding painted the same colour as the bar so the strip
  /// transitions with it.
  final double topInset;

  static double get height => 56.h;

  @override
  Widget build(BuildContext context) {
    final titleColor = AppScrollFrostedHeaderChrome.foregroundColor(
      scrollProgress,
    );
    // Default AppHexagonAvatar width — keep the ignored footprint in sync.
    final avatarWidth = 36.w;

    // Chrome is visual-only so vertical drags on the scrolled summary card
    // under this overlay reach the scroll view. Only the avatar hit target
    // below accepts pointers (profile sheet).
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IgnorePointer(
          child: AppScrollFrostedHeaderChrome(
            scrollProgress: scrollProgress,
            restingColor: AppColors.profileHeaderBackground,
            topInset: topInset,
            child: SizedBox(
              height: height,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Row(
                  children: [
                    _Logo(logoUrl: logoUrl, name: organisationName),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Text(
                        organisationName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.subtitleSmSemiBold.copyWith(
                          color: titleColor,
                        ),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    // Layout footprint only — real avatar is the Stack overlay.
                    ExcludeSemantics(
                      child: SizedBox(
                        width: avatarWidth,
                        height: avatarWidth,
                        child: AppHexagonAvatar(imageUrl: avatarUrl),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: topInset,
          right: 16.w,
          height: height,
          child: Center(
            child: AppHexagonAvatar(
              imageUrl: avatarUrl,
              onTap: onAvatarTap,
              semanticsLabel: avatarSemanticsLabel,
            ),
          ),
        ),
      ],
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo({required this.logoUrl, required this.name});

  final String? logoUrl;
  final String name;

  @override
  Widget build(BuildContext context) {
    final url = isUsableLogoUrl(logoUrl) ? logoUrl!.trim() : null;
    final isAsset = url != null && url.startsWith('assets/');
    const borderWidth = 2.0;
    final size = 36.w;
    final outerRadius = size * 0.22;

    Widget mark;
    if (url == null) {
      mark = _initial(name);
    } else if (isAsset) {
      mark = Transform.scale(
        scale: 1.25,
        child: Image.asset(
          url,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => _initial(name),
        ),
      );
    } else {
      mark = Transform.scale(
        scale: 1.25,
        child: Image.network(
          url,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => _initial(name),
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(borderWidth),
      decoration: BoxDecoration(
        color: const Color(0xFFD6DAE1),
        borderRadius: BorderRadius.circular(outerRadius),
      ),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white,
          // Concentric with the grey ring so both corners follow the same curve.
          borderRadius: BorderRadius.circular(outerRadius - borderWidth),
        ),
        child: mark,
      ),
    );
  }

  Widget _initial(String name) {
    return Center(
      child: Text(
        name.isEmpty ? '' : name.characters.first.toUpperCase(),
        style: AppTypography.calloutSm.copyWith(
          color: AppColors.primary1,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
