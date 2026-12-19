import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:morphable_shape/morphable_shape.dart';

import '../../core/constants/app_assets.dart';
import '../../core/utils/avatar_url.dart';

/// Rounded hexagonal avatar with an optional white border, matching the
/// dashboard Figma polygon profile image.
///
/// The hexagon is built with [PolygonShapeBorder] from `morphable_shape`, the
/// same shape used by `ProfileImageWithBackground`, then stretched to fill the
/// full width and height of the avatar box.
///
/// [imageUrl] may be a remote URL or a bundled asset path (`assets/...`).
/// When null/empty/unloadable, renders [AppAssets.hexagonProfilePhotoDefault]
/// directly (asset already includes hexagon, border, and silhouette).
///
/// Set [showBorder] to `false` for large modal / profile presentations where
/// the design uses a borderless hexagon.
class AppHexagonAvatar extends StatefulWidget {
  const AppHexagonAvatar({
    super.key,
    this.imageUrl,
    this.width,
    this.onTap,
    this.semanticsLabel,
    this.showBorder = true,
    this.shadows,
  });

  final String? imageUrl;

  /// Outer width including the border. Defaults to `36.w`.
  final double? width;
  final VoidCallback? onTap;
  final String? semanticsLabel;

  /// When `true` (default), draws the white concentric hexagon ring used on
  /// the dashboard app bar. Modal sheets omit the ring. Ignored for the
  /// default SVG (border is baked into the asset).
  final bool showBorder;

  /// Optional shadows that follow the hexagon outline. Null keeps the
  /// original look. Spread is ignored. Applied for photo and default states.
  final List<BoxShadow>? shadows;

  @override
  State<AppHexagonAvatar> createState() => _AppHexagonAvatarState();
}

class _AppHexagonAvatarState extends State<AppHexagonAvatar> {
  // Figma: the photo is a 34 x 34 square inside a 30 x 33.2 hexagon mask,
  // placed 3.8px below the hexagon's top and centred horizontally.
  static const double _photoWidthRatio = 34 / 30; // photo width / hexagon width
  static const double _photoTopRatio = 3.8 / 33.2; // headroom / hexagon height

  static const Color _greyColor = Color(0xFFE4E2DF);

  // Corner rounding (percentage of the polygon) for the outer and inner
  // hexagons. The inner one is slightly tighter so the white ring looks even.
  static const double _outerCornerPercent = 25;
  static const double _innerCornerPercent = 23;

  // Original asset viewBox 162×172; hexagon+border mask at (30.58, 18.31) 101×111.
  static const double _defaultSvgVbW = 162;
  static const double _defaultSvgVbH = 172;
  static const double _defaultSvgHexLeft = 30.5786;
  static const double _defaultSvgHexTop = 18.312;
  static const double _defaultSvgHexW = 101;
  static const double _defaultSvgHexH = 111;

  bool _loadFailed = false;

  bool get _isAsset =>
      widget.imageUrl != null && widget.imageUrl!.startsWith('assets/');

  @override
  void didUpdateWidget(covariant AppHexagonAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl != widget.imageUrl) {
      _loadFailed = false;
    }
  }

  void _onImageError() {
    if (_loadFailed) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_loadFailed) setState(() => _loadFailed = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Figma: inner photo 30 x 33.2, with a white border around it.
    final w = widget.width ?? 36.w;
    final h = w * 33.2 / 30;
    final url = widget.imageUrl;
    final useDefault = !isUsableAvatarUrl(url) || _loadFailed;

    final Widget content;
    if (useDefault) {
      // Asset unchanged — scale/offset so the hexagon body matches w × h.
      content = _buildDefaultSvg(w, h);
    } else {
      final photoUrl = url!;
      final border = widget.showBorder ? w / 16 : 0.0;

      final photo = ColoredBox(
        color: _greyColor,
        child: LayoutBuilder(
          builder: (context, constraints) => _buildPhoto(
            constraints.maxWidth,
            constraints.maxHeight,
            photoUrl,
          ),
        ),
      );

      content = SizedBox(
        width: w,
        height: h,
        child: ClipPath(
          clipper: const _FitHexagonClipper(cornerPercent: _outerCornerPercent),
          child: widget.showBorder
              ? ColoredBox(
                  color: Colors.white,
                  child: Padding(
                    padding: EdgeInsets.all(border),
                    child: ClipPath(
                      clipper: const _FitHexagonClipper(
                        cornerPercent: _innerCornerPercent,
                      ),
                      child: photo,
                    ),
                  ),
                )
              : photo,
        ),
      );
    }

    final shadowList = widget.shadows;
    if (shadowList != null && shadowList.isNotEmpty) {
      return _wrapInteraction(
        CustomPaint(
          // Painted behind the child, so the photo covers the shadow's inside.
          painter: _HexagonShadowPainter(
            shadows: shadowList,
            cornerPercent: _outerCornerPercent,
          ),
          child: content,
        ),
      );
    }

    return _wrapInteraction(content);
  }

  /// Renders the original default SVG so its hexagon body fills [w]×[h].
  ///
  /// Uses a uniform scale (width-based) and a small top inset so the tip is
  /// not clipped by parent scroll/refresh clip edges.
  Widget _buildDefaultSvg(double w, double h) {
    final scale = w / _defaultSvgHexW;
    final svgW = _defaultSvgVbW * scale;
    final svgH = _defaultSvgVbH * scale;
    final hexH = _defaultSvgHexH * scale;
    // Keep tip a couple of pixels inside the layout box (avoids flat clip).
    const tipInset = 2.0;
    final left = -_defaultSvgHexLeft * scale;
    final top = tipInset + (h - hexH) / 2 - _defaultSvgHexTop * scale;

    return SizedBox(
      width: w,
      height: h,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: left,
            top: top,
            width: svgW,
            height: svgH,
            child: SvgPicture.asset(
              AppAssets.hexagonProfilePhotoDefault,
              width: svgW,
              height: svgH,
              fit: BoxFit.fill,
              // SVG filter shadow is unreliable in flutter_svg; we paint
              // [shadows] separately. Hide the baked filter's overflow clip.
              allowDrawingOutsideViewBox: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _wrapInteraction(Widget content) {
    if (widget.onTap != null) {
      content = GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: content,
      );
    }

    if (widget.semanticsLabel != null) {
      content = Semantics(
        label: widget.semanticsLabel,
        button: widget.onTap != null,
        child: content,
      );
    }

    return content;
  }

  /// [innerW] / [innerH] are the size of the hexagon that masks the photo.
  Widget _buildPhoto(double innerW, double innerH, String url) {
    // Figma layout: a square photo, wider than the hexagon, pushed down so the
    // head has headroom. The sides and bottom are cropped by the hexagon.
    final photoSize = innerW * _photoWidthRatio;
    final photoTop = innerH * _photoTopRatio;
    final photoLeft = (innerW - photoSize) / 2;

    Widget photoBox({required bool reportError}) => SizedBox(
      width: photoSize,
      height: photoSize,
      child: _image(url, reportError: reportError),
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Headroom fill: stretch the photo's top rows upward so the gap above
        // the photo always matches its own background (any colour/gradient).
        Positioned(
          left: photoLeft,
          top: 0,
          width: photoSize,
          height: photoTop + 1, // +1 overlaps the photo to avoid a seam
          child: FittedBox(
            fit: BoxFit.fill,
            child: ClipRect(
              child: Align(
                alignment: Alignment.topCenter,
                heightFactor: 0.02,
                child: photoBox(reportError: false),
              ),
            ),
          ),
        ),
        // The photo itself
        Positioned(
          left: photoLeft,
          top: photoTop,
          width: photoSize,
          height: photoSize,
          child: photoBox(reportError: true),
        ),
      ],
    );
  }

  Widget _image(String url, {required bool reportError}) {
    void onError(Object error, StackTrace? stackTrace) {
      if (reportError) _onImageError();
    }

    return _isAsset
        ? Image.asset(
            url,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            errorBuilder: (context, error, stackTrace) {
              onError(error, stackTrace);
              return const SizedBox.shrink();
            },
          )
        : Image.network(
            url,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            errorBuilder: (context, error, stackTrace) {
              onError(error, stackTrace);
              return const SizedBox.shrink();
            },
          );
  }
}

/// Clips to a `morphable_shape` rounded hexagon, then stretches the path so
/// its bounds fill the whole box (full width and full height).
class _FitHexagonClipper extends CustomClipper<Path> {
  const _FitHexagonClipper({required this.cornerPercent});

  /// Corner rounding as a percentage of the polygon.
  final double cornerPercent;

  @override
  Path getClip(Size size) {
    final shape = PolygonShapeBorder(
      sides: 6,
      cornerRadius: cornerPercent.toPercentLength,
      cornerStyle: CornerStyle.rounded,
    );

    // Build the hexagon in a square, measure what was actually drawn, then
    // scale and move it so it exactly fills [size].
    final side = size.shortestSide;
    final raw = shape.getOuterPath(Rect.fromLTWH(0, 0, side, side));
    final bounds = raw.getBounds();
    if (bounds.width <= 0 || bounds.height <= 0) return raw;

    final sx = size.width / bounds.width;
    final sy = size.height / bounds.height;

    final matrix = Matrix4.identity()
      ..scale(sx, sy)
      ..translate(-bounds.left, -bounds.top);

    return raw.transform(matrix.storage);
  }

  @override
  bool shouldReclip(covariant _FitHexagonClipper old) =>
      old.cornerPercent != cornerPercent;
}

/// Paints blurred copies of the hexagon outline for [AppHexagonAvatar.shadows].
class _HexagonShadowPainter extends CustomPainter {
  const _HexagonShadowPainter({
    required this.shadows,
    required this.cornerPercent,
  });

  final List<BoxShadow> shadows;
  final double cornerPercent;

  @override
  void paint(Canvas canvas, Size size) {
    final path = _FitHexagonClipper(cornerPercent: cornerPercent).getClip(size);
    for (final shadow in shadows) {
      // BoxShadow.toPaint() applies the blur, so this matches CSS blur.
      canvas.drawPath(path.shift(shadow.offset), shadow.toPaint());
    }
  }

  @override
  bool shouldRepaint(covariant _HexagonShadowPainter old) =>
      old.cornerPercent != cornerPercent || old.shadows != shadows;
}
