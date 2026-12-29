import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

/// Reusable agricultural background featuring a layered pastel-green gradient,
/// rolling green fields, curved crop rows, subtle sprout motifs, and a distant
/// tractor silhouette that blends naturally behind white cards.
class AgriBackground extends StatelessWidget {
  final Widget child;
  final bool showLandscapeAsset;
  final double landscapeOpacity;

  const AgriBackground({
    super.key,
    required this.child,
    this.showLandscapeAsset = true,
    this.landscapeOpacity = 0.34,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Base soft pastel green gradient (#F2FAEF -> #E8F7E5)
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: AppColors.softFieldGradient),
          ),
        ),
        // Generated agricultural landscape illustration blended softly
        if (showLandscapeAsset)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 300,
            child: IgnorePointer(
              child: Opacity(
                opacity: landscapeOpacity,
                child: ShaderMask(
                  shaderCallback: (rect) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black],
                    stops: [0.0, 0.45],
                  ).createShader(rect),
                  blendMode: BlendMode.dstIn,
                  child: Image.asset(
                    'assets/images/agri_landscape_bg.jpg',
                    fit: BoxFit.cover,
                    alignment: Alignment.bottomCenter,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ),
        // Lightweight vector rolling green hills, crop rows & subtle tractor
        if (showLandscapeAsset)
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _RollingFieldsPainter(opacity: landscapeOpacity * 0.65),
              ),
            ),
          ),
        // Actual screen content
        child,
      ],
    );
  }
}

class _RollingFieldsPainter extends CustomPainter {
  final double opacity;
  const _RollingFieldsPainter({required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final alphaScale = (opacity / 0.34).clamp(0.4, 1.4);

    // Soft botanical sun/leaf glow circles near top corners
    canvas.drawCircle(
      Offset(w * 0.93, h * 0.06),
      w * 0.14,
      Paint()..color = AppColors.primaryLight.withValues(alpha: 0.20 * alphaScale),
    );
    canvas.drawCircle(
      Offset(w * 0.05, h * 0.14),
      w * 0.10,
      Paint()..color = AppColors.primaryLight.withValues(alpha: 0.14 * alphaScale),
    );

    // Distant rolling hill
    final farHill = Path()
      ..moveTo(0, h * 0.80)
      ..quadraticBezierTo(w * 0.24, h * 0.69, w * 0.52, h * 0.77)
      ..quadraticBezierTo(w * 0.78, h * 0.84, w, h * 0.73)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      farHill,
      Paint()..color = AppColors.primaryLight.withValues(alpha: 0.24 * alphaScale),
    );

    // Mid green field
    final midHill = Path()
      ..moveTo(0, h * 0.86)
      ..quadraticBezierTo(w * 0.30, h * 0.80, w * 0.62, h * 0.87)
      ..quadraticBezierTo(w * 0.84, h * 0.92, w, h * 0.83)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      midHill,
      Paint()..color = AppColors.primary.withValues(alpha: 0.10 * alphaScale),
    );

    // Curved crop row lines on the mid field
    final rowPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.11 * alphaScale)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    for (int i = 0; i < 3; i++) {
      final dy = i * 16.0;
      final rowPath = Path()
        ..moveTo(0, h * 0.89 + dy)
        ..quadraticBezierTo(w * 0.35, h * 0.84 + dy, w, h * 0.91 + dy);
      canvas.drawPath(rowPath, rowPaint);
    }

    // Foreground dark-green ridge
    final frontHill = Path()
      ..moveTo(0, h * 0.93)
      ..quadraticBezierTo(w * 0.25, h * 0.98, w * 0.56, h * 0.92)
      ..quadraticBezierTo(w * 0.80, h * 0.87, w, h * 0.94)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      frontHill,
      Paint()..color = AppColors.primaryDark.withValues(alpha: 0.09 * alphaScale),
    );

    // Subtle distant tractor silhouette on the mid hill (right side)
    _drawMiniTractor(
      canvas,
      Offset(w * 0.80, h * 0.79),
      color: AppColors.primaryDark.withValues(alpha: 0.16 * alphaScale),
    );

    // Small decorative plant sprouts along the foreground
    _drawSprout(canvas, Offset(w * 0.08, h * 0.91), alphaScale);
    _drawSprout(canvas, Offset(w * 0.18, h * 0.94), alphaScale);
    _drawSprout(canvas, Offset(w * 0.88, h * 0.90), alphaScale);
  }

  void _drawMiniTractor(Canvas canvas, Offset origin, {required Color color}) {
    final p = Paint()..color = color;
    // Tractor body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(origin.dx, origin.dy, 26, 12),
        const Radius.circular(3),
      ),
      p,
    );
    // Cab
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(origin.dx + 4, origin.dy - 9, 12, 10),
        const Radius.circular(2),
      ),
      p,
    );
    // Rear big wheel + front small wheel
    canvas.drawCircle(Offset(origin.dx + 7, origin.dy + 13), 6.5, p);
    canvas.drawCircle(Offset(origin.dx + 22, origin.dy + 14), 4.2, p);
  }

  void _drawSprout(Canvas canvas, Offset base, double alphaScale) {
    final stemPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.22 * alphaScale)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(base, Offset(base.dx, base.dy - 12), stemPaint);

    final leafPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.20 * alphaScale);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(base.dx - 5, base.dy - 9),
        width: 9,
        height: 5,
      ),
      leafPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(base.dx + 5, base.dy - 11),
        width: 9,
        height: 5,
      ),
      leafPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RollingFieldsPainter oldDelegate) =>
      oldDelegate.opacity != opacity;
}

/// Reusable rounded agricultural illustration frame.
/// Renders crisp custom-painted vector cartoon illustrations (farmer, tractor,
/// CHC shop) directly in Flutter for zero-latency, strict green-palette visuals.
class AgriIllustration extends StatelessWidget {
  final String assetPath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final IconData fallbackIcon;
  final double borderRadius;
  final bool showBorder;

  const AgriIllustration({
    super.key,
    required this.assetPath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.fallbackIcon = Icons.agriculture,
    this.borderRadius = 20,
    this.showBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    final kind = _resolveKind(assetPath, fallbackIcon);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.paleGreen,
        borderRadius: BorderRadius.circular(borderRadius),
        border: showBorder
            ? Border.all(
                color: Colors.white.withValues(alpha: 0.9),
                width: 2.5,
              )
            : null,
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.14),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        assetPath,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => CustomPaint(
          painter: _AgriVectorIllustrationPainter(kind: kind),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }

  static _IllustrationKind _resolveKind(String path, IconData fallback) {
    if (path.contains('avatar')) return _IllustrationKind.farmerAvatar;
    if (path.contains('vendor')) return _IllustrationKind.vendorShop;
    if (fallback == Icons.storefront) return _IllustrationKind.vendorShop;
    return _IllustrationKind.farmerWelcome;
  }
}

enum _IllustrationKind { farmerWelcome, farmerAvatar, vendorShop }

class _AgriVectorIllustrationPainter extends CustomPainter {
  final _IllustrationKind kind;
  const _AgriVectorIllustrationPainter({required this.kind});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft pale-green sky backdrop
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFF2FAEF), Color(0xFFDDF4DA)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    // Rolling green hills inside the illustration frame
    final hill1 = Path()
      ..moveTo(0, h * 0.72)
      ..quadraticBezierTo(w * 0.35, h * 0.56, w * 0.72, h * 0.68)
      ..quadraticBezierTo(w * 0.88, h * 0.73, w, h * 0.65)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(hill1, Paint()..color = AppColors.primaryLight);

    final hill2 = Path()
      ..moveTo(0, h * 0.80)
      ..quadraticBezierTo(w * 0.32, h * 0.73, w * 0.65, h * 0.82)
      ..quadraticBezierTo(w * 0.85, h * 0.87, w, h * 0.78)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(hill2, Paint()..color = AppColors.primary);

    switch (kind) {
      case _IllustrationKind.farmerAvatar:
        _drawCartoonFarmer(
          canvas,
          center: Offset(w * 0.50, h * 0.60),
          scale: (h / 100).clamp(0.6, 2.0),
          avatarOnly: true,
        );
        break;

      case _IllustrationKind.farmerWelcome:
        _drawCartoonTractor(
          canvas,
          origin: Offset(w * 0.50, h * 0.53),
          scale: (h / 145).clamp(0.6, 1.5),
        );
        _drawCartoonFarmer(
          canvas,
          center: Offset(w * 0.28, h * 0.63),
          scale: (h / 135).clamp(0.6, 1.5),
          avatarOnly: false,
        );
        break;

      case _IllustrationKind.vendorShop:
        _drawChcShop(
          canvas,
          origin: Offset(w * 0.44, h * 0.28),
          scale: (h / 145).clamp(0.6, 1.5),
        );
        _drawCartoonTractor(
          canvas,
          origin: Offset(w * 0.58, h * 0.59),
          scale: (h / 175).clamp(0.5, 1.25),
        );
        _drawCartoonFarmer(
          canvas,
          center: Offset(w * 0.26, h * 0.63),
          scale: (h / 138).clamp(0.6, 1.4),
          avatarOnly: false,
          isVendor: true,
        );
        break;
    }
  }

  void _drawCartoonFarmer(
    Canvas canvas, {
    required Offset center,
    required double scale,
    required bool avatarOnly,
    bool isVendor = false,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);

    const skin = Color(0xFFE8BE9E);
    const hair = Color(0xFF1F2E22);

    // Body (white kurta + green vest/sash)
    if (!avatarOnly) {
      // Legs/dhoti
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-12, 14, 24, 24),
          const Radius.circular(6),
        ),
        Paint()..color = isVendor ? AppColors.primaryDark : Colors.white,
      );
      // Waving left arm
      canvas.drawLine(
        const Offset(-14, -4),
        const Offset(-28, -18),
        Paint()
          ..color = Colors.white
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(
        const Offset(-29, -20),
        4.2,
        Paint()..color = skin,
      );
      // Right arm
      canvas.drawLine(
        const Offset(14, -4),
        const Offset(22, 10),
        Paint()
          ..color = Colors.white
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(
        const Offset(23, 12),
        4.0,
        Paint()..color = skin,
      );
    }

    // Torso (white kurta)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-15, -10, 30, 28),
        const Radius.circular(10),
      ),
      Paint()..color = Colors.white,
    );
    // Green vest / sash
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-10, -10, 20, 24),
        const Radius.circular(6),
      ),
      Paint()..color = isVendor ? AppColors.primary : AppColors.primaryDark,
    );

    // Neck + Head
    canvas.drawRect(
      const Rect.fromLTWH(-4, -17, 8, 9),
      Paint()..color = skin,
    );
    canvas.drawCircle(const Offset(0, -27), 13, Paint()..color = skin);

    // Turban / Cap (green & white)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-14, -44, 28, 13),
        const Radius.circular(8),
      ),
      Paint()..color = isVendor ? AppColors.primaryDark : AppColors.primary,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-11, -37, 22, 4),
        const Radius.circular(3),
      ),
      Paint()..color = Colors.white,
    );

    // Eyes & smile
    canvas.drawCircle(const Offset(-4.5, -27), 1.7, Paint()..color = hair);
    canvas.drawCircle(const Offset(4.5, -27), 1.7, Paint()..color = hair);
    final smile = Path()
      ..moveTo(-4, -22)
      ..quadraticBezierTo(0, -18.5, 4, -22);
    canvas.drawPath(
      smile,
      Paint()
        ..color = hair
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );

    canvas.restore();
  }

  void _drawCartoonTractor(
    Canvas canvas, {
    required Offset origin,
    required double scale,
  }) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(scale);

    // Exhaust pipe
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(44, -10, 4, 18),
        const Radius.circular(2),
      ),
      Paint()..color = AppColors.primaryDark,
    );
    // Cab frame
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(6, -20, 26, 26),
        const Radius.circular(6),
      ),
      Paint()..color = AppColors.primaryDark,
    );
    // Cab window
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(10, -16, 18, 15),
        const Radius.circular(4),
      ),
      Paint()..color = AppColors.paleGreen,
    );
    // Hood / engine body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(4, 2, 54, 22),
        const Radius.circular(7),
      ),
      Paint()..color = AppColors.primary,
    );
    // White stripe on hood
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(32, 8, 22, 5),
        const Radius.circular(2),
      ),
      Paint()..color = Colors.white,
    );

    // Big rear wheel
    canvas.drawCircle(
      const Offset(14, 26),
      15,
      Paint()..color = AppColors.primaryDark,
    );
    canvas.drawCircle(
      const Offset(14, 26),
      7.5,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      const Offset(14, 26),
      3.5,
      Paint()..color = AppColors.primary,
    );

    // Front wheel
    canvas.drawCircle(
      const Offset(50, 29),
      10,
      Paint()..color = AppColors.primaryDark,
    );
    canvas.drawCircle(
      const Offset(50, 29),
      4.8,
      Paint()..color = Colors.white,
    );

    canvas.restore();
  }

  void _drawChcShop(
    Canvas canvas, {
    required Offset origin,
    required double scale,
  }) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(scale);

    // White shed wall
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 14, 78, 48),
        const Radius.circular(8),
      ),
      Paint()..color = Colors.white,
    );
    // Green pitched roof
    final roof = Path()
      ..moveTo(-6, 18)
      ..lineTo(39, -4)
      ..lineTo(84, 18)
      ..close();
    canvas.drawPath(roof, Paint()..color = AppColors.primaryDark);

    // Green awning & door
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(8, 26, 36, 36),
        const Radius.circular(4),
      ),
      Paint()..color = AppColors.paleGreen,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(50, 26, 20, 18),
        const Radius.circular(4),
      ),
      Paint()..color = AppColors.primaryLight,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AgriVectorIllustrationPainter oldDelegate) =>
      oldDelegate.kind != kind;
}
