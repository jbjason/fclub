import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Geometric orbital ring artwork framing an accent icon medallion, matching
/// quran_for_all's signature destination and state illustrations.
class LockerOrbitArtwork extends StatelessWidget {
  const LockerOrbitArtwork({
    super.key,
    required this.icon,
    required this.accent,
    this.size = 76,
    this.onDarkBanner = false,
  });

  final IconData icon;
  final Color accent;
  final double size;
  final bool onDarkBanner;

  @override
  Widget build(BuildContext context) {
    final dim = size.r;
    final coreDim = (size * 0.62).r;
    final fg = onDarkBanner ? Colors.white : accent;
    final bg = onDarkBanner
        ? Colors.white.withValues(alpha: 0.14)
        : accent.withValues(alpha: 0.12);
    final ringColor = onDarkBanner ? Colors.white : accent;

    return Semantics(
      excludeSemantics: true,
      child: SizedBox(
        width: dim,
        height: dim,
        child: CustomPaint(
          painter: _OrbitPainter(color: ringColor, scale: dim / 86),
          child: Center(
            child: Container(
              width: coreDim,
              height: coreDim,
              decoration: BoxDecoration(
                color: bg,
                shape: BoxShape.circle,
                border: Border.all(
                  color: ringColor.withValues(alpha: onDarkBanner ? 0.28 : 0.32),
                ),
              ),
              child: Icon(icon, color: fg, size: (size * 0.30).r),
            ),
          ),
        ),
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  const _OrbitPainter({required this.color, required this.scale});

  final Color color;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final paint = Paint()
      ..color = color.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    canvas.drawCircle(center, 38 * scale, paint);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(0.72);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 76 * scale, height: 44 * scale),
      paint,
    );
    canvas.restore();
    canvas.drawCircle(
      Offset(center.dx + 26 * scale, center.dy - 26 * scale),
      3 * scale,
      Paint()..color = color.withValues(alpha: 0.85),
    );
  }

  @override
  bool shouldRepaint(covariant _OrbitPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.scale != scale;
  }
}
