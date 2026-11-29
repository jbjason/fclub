import 'package:fclub/core/constants/my_color.dart';
import 'package:flutter/material.dart';

/// Adds quran_for_all's multi-stop page surface gradient, soft radial ambient
/// glow orbs, and faint concentric geometric rings behind feature pages without
/// blocking gestures or altering layout.
class FeatureAmbientBackground extends StatelessWidget {
  const FeatureAmbientBackground({
    super.key,
    required this.accent,
    required this.secondaryAccent,
    required this.child,
  });

  final Color accent;
  final Color secondaryAccent;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgGradient = isDark
        ? const LinearGradient(
            colors: [
              MyColor.darkSurface,
              Color(0xFF101A2D),
              Color(0xFF17243A),
            ],
            stops: [0.0, 0.55, 1.0],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          )
        : const LinearGradient(
            colors: [
              MyColor.surfaceContainerLow,
              MyColor.surface,
              MyColor.surfaceContainer,
            ],
            stops: [0.0, 0.5, 1.0],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          );

    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: DecoratedBox(
              decoration: BoxDecoration(gradient: bgGradient),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Positioned(
                    top: -175,
                    right: -135,
                    child: _AmbientOrb(
                      size: 380,
                      color: (isDark ? MyColor.primaryFixedDim : secondaryAccent)
                          .withValues(alpha: isDark ? 0.13 : 0.08),
                    ),
                  ),
                  Positioned(
                    top: 260,
                    left: -180,
                    child: _AmbientOrb(
                      size: 380,
                      color: (isDark ? MyColor.emerald : accent).withValues(
                        alpha: isDark ? 0.10 : 0.06,
                      ),
                    ),
                  ),
                  Positioned(
                    right: -155,
                    bottom: -215,
                    child: _AmbientOrb(
                      size: 400,
                      color: (isDark ? MyColor.secondaryFixedDim : accent)
                          .withValues(alpha: isDark ? 0.075 : 0.05),
                    ),
                  ),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _AmbientRingPattern(
                          isDark: isDark,
                          stroke: isDark
                              ? MyColor.secondaryFixedDim
                              : MyColor.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _AmbientOrb extends StatelessWidget {
  const _AmbientOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [color, color.withValues(alpha: 0)],
            ),
          ),
        ),
      ),
    );
  }
}

class _AmbientRingPattern extends CustomPainter {
  const _AmbientRingPattern({required this.isDark, required this.stroke});

  final bool isDark;
  final Color stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = stroke.withValues(alpha: isDark ? 0.055 : 0.04)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (final radius in const [82.0, 142.0, 208.0]) {
      canvas.drawCircle(Offset(size.width + 24, 32), radius, paint);
    }
    for (final radius in const [70.0, 122.0, 178.0]) {
      canvas.drawCircle(Offset(-32, size.height - 56), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _AmbientRingPattern oldDelegate) {
    return oldDelegate.isDark != isDark || oldDelegate.stroke != stroke;
  }
}
