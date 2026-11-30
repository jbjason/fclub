import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Compact luxury card chrome aligned with quran_for_all's layered card aesthetic.
class PackCardShell extends StatelessWidget {
  const PackCardShell({
    super.key,
    required this.child,
    this.accent,
    this.padding,
    this.margin = EdgeInsets.zero,
    this.borderRadius,
    this.onTap,
  });

  final Widget child;
  final Color? accent;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry margin;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final themeColors = context.appColors;
    final isDark = themeColors.isDark;
    final resolvedAccent = accent ?? themeColors.primary;
    final radius = borderRadius ?? BorderRadius.circular(15.r);
    final baseSurface = isDark
        ? MyColor.darkSurfaceContainerHigh
        : colorScheme.surfaceContainerLowest;
    final tintedStart = Color.lerp(
      baseSurface,
      resolvedAccent,
      isDark ? 0.11 : 0.055,
    )!;

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.22),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : [
                BoxShadow(
                  color: colorScheme.shadow.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
                BoxShadow(
                  color: colorScheme.shadow.withValues(alpha: 0.025),
                  blurRadius: 22,
                  offset: const Offset(0, 8),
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
            padding: padding ?? EdgeInsets.all(11.w),
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [tintedStart, baseSurface],
              ),
              border: Border.all(
                color: resolvedAccent.withValues(alpha: isDark ? 0.24 : 0.16),
                width: 0.9,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
