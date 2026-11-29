import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Refined Locker card surface inspired by quran_for_all's layered card style:
/// crisp white or midnight card fill, restrained top-left accent wash, hairline
/// outline border, and soft two-layer elevation shadows.
class LockerCardShell extends StatelessWidget {
  const LockerCardShell({
    super.key,
    required this.accent,
    required this.child,
    this.onTap,
    this.padding,
    this.borderRadius,
    this.margin,
  });

  final Color accent;
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = context.appColors.isDark;
    final radius = borderRadius ?? BorderRadius.circular(18.r);
    final baseSurface = isDark
        ? MyColor.darkSurfaceContainerHigh
        : colorScheme.surfaceContainerLowest;
    final tintedStart = Color.lerp(baseSurface, accent, isDark ? 0.11 : 0.055)!;

    final card = Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.24),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ]
            : [
                BoxShadow(
                  color: colorScheme.shadow.withValues(alpha: 0.055),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
                BoxShadow(
                  color: colorScheme.shadow.withValues(alpha: 0.025),
                  blurRadius: 28,
                  offset: const Offset(0, 10),
                ),
              ],
      ),
      child: Material(
        color: baseSurface,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            padding: padding ?? EdgeInsets.all(13.w),
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                colors: [tintedStart, baseSurface],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(
                color: accent.withValues(alpha: isDark ? 0.24 : 0.16),
                width: 0.9,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );

    return margin == null ? card : Container(margin: margin, child: card);
  }
}

/// Restrained icon medallion matching quran_for_all's subtle tinted badges.
class LockerCardIcon extends StatelessWidget {
  const LockerCardIcon({
    super.key,
    required this.icon,
    required this.accent,
    this.size = 42,
  });

  final IconData icon;
  final Color accent;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = context.appColors.isDark;
    return Container(
      width: size.r,
      height: size.r,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: isDark ? 0.16 : 0.11),
        borderRadius: BorderRadius.circular((size * 0.34).r),
        border: Border.all(
          color: accent.withValues(alpha: isDark ? 0.28 : 0.22),
          width: 0.9,
        ),
      ),
      child: Icon(icon, color: accent, size: (size * 0.46).r),
    );
  }
}
