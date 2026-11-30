import 'dart:math' as math;

import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Compact multi-stop luxury gradient banner aligned with quran_for_all's dark
/// indigo/emerald signature style, dual-layer ambient shadows, and scaled orbit rings.
class PackGradientBanner extends StatelessWidget {
  const PackGradientBanner({
    super.key,
    required this.child,
    this.gradient,
    this.shadowColor,
    this.borderRadius,
    this.padding,
    this.showWatermark = true,
  });

  final Widget child;
  final LinearGradient? gradient;
  final Color? shadowColor;
  final double? borderRadius;
  final EdgeInsetsGeometry? padding;
  final bool showWatermark;

  @override
  Widget build(BuildContext context) {
    final themeColors = context.appColors;
    final resolvedGradient = gradient ?? defaultHeroGradient(themeColors);
    final radius = BorderRadius.circular(borderRadius ?? 20.r);
    final shadowBase = shadowColor ?? resolvedGradient.colors.first;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: resolvedGradient,
        borderRadius: radius,
        border: Border.all(
          color: Colors.white.withValues(alpha: themeColors.isDark ? 0.10 : 0.14),
          width: 0.9,
        ),
        boxShadow: [
          BoxShadow(
            color: shadowBase.withValues(alpha: themeColors.isDark ? 0.30 : 0.22),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: shadowBase.withValues(alpha: themeColors.isDark ? 0.14 : 0.08),
            blurRadius: 38,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            if (showWatermark)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: const _BannerOrbitPainter()),
                ),
              ),
            Padding(padding: padding ?? EdgeInsets.all(13.w), child: child),
          ],
        ),
      ),
    );
  }

  static LinearGradient defaultHeroGradient(AppThemeColors colors) {
    return colors.isDark
        ? const LinearGradient(
            colors: [Color(0xFF090F20), Color(0xFF1A294E), Color(0xFF177A6B)],
            stops: [0.0, 0.56, 1.0],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        : const LinearGradient(
            colors: [Color(0xFF11163F), Color(0xFF352777), Color(0xFF6848E8)],
            stops: [0.0, 0.52, 1.0],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );
  }

  static LinearGradient verifyHeroGradient(AppThemeColors colors) {
    return colors.isDark
        ? const LinearGradient(
            colors: [Color(0xFF0A2022), Color(0xFF0F4C45), Color(0xFF27866F)],
            stops: [0.0, 0.54, 1.0],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        : const LinearGradient(
            colors: [Color(0xFF0A2533), Color(0xFF0E5E73), Color(0xFF08AFCB)],
            stops: [0.0, 0.54, 1.0],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );
  }
}

class _BannerOrbitPainter extends CustomPainter {
  const _BannerOrbitPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = (math.min(size.width, size.height) / 170).clamp(0.62, 1.12);
    final ringPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.065)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final center = Offset(size.width - 14 * scale, 14 * scale);
    for (final factor in const [36.0, 64.0, 96.0]) {
      canvas.drawCircle(center, factor * scale, ringPaint);
    }

    final glowRadius = 86 * scale;
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.10),
          Colors.white.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: glowRadius));
    canvas.drawCircle(center, glowRadius, glowPaint);
  }

  @override
  bool shouldRepaint(covariant _BannerOrbitPainter oldDelegate) => false;
}
