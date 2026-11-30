import 'dart:io';

import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../data/model/pack_item.dart';
import '../../data/pack_item_icons.dart';

/// Compact tappable item card representing a single packable item.
class PackItemCard extends StatefulWidget {
  const PackItemCard({
    required this.item,
    required this.onTap,
    this.onLongPress,
    super.key,
  });

  final PackItem item;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  State<PackItemCard> createState() => _PackItemCardState();
}

class _PackItemCardState extends State<PackItemCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 110),
      lowerBound: 0.0,
      upperBound: 0.07,
    );
    _scale = Tween<double>(
      begin: 1.0,
      end: 0.93,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _onTapDown(TapDownDetails _) => _ctrl.forward();
  Future<void> _onTapUp(TapUpDetails _) async {
    await _ctrl.reverse();
    widget.onTap();
  }

  Future<void> _onTapCancel() => _ctrl.reverse();

  @override
  Widget build(BuildContext context) {
    final packed = widget.item.isPacked;
    final colorScheme = Theme.of(context).colorScheme;
    final themeColors = context.appColors;
    final isDark = themeColors.isDark;
    final baseSurface = isDark
        ? MyColor.darkSurfaceContainerHigh
        : colorScheme.surfaceContainerLowest;
    final accent = isDark ? themeColors.secondary : themeColors.primary;
    final radius = BorderRadius.circular(14.r);

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onLongPress: widget.onLongPress,
      child: AnimatedBuilder(
        animation: _scale,
        builder: (_, child) =>
            Transform.scale(scale: _scale.value, child: child),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            borderRadius: radius,
            color: packed ? null : baseSurface,
            gradient: packed
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.lerp(baseSurface, accent, isDark ? 0.20 : 0.11)!,
                      baseSurface,
                    ],
                  )
                : null,
            border: Border.all(
              color: packed
                  ? accent.withValues(alpha: isDark ? 0.58 : 0.45)
                  : colorScheme.outlineVariant.withValues(alpha: 0.48),
              width: packed ? 1.2 : 0.8,
            ),
            boxShadow: packed
                ? [
                    BoxShadow(
                      color: accent.withValues(alpha: isDark ? 0.22 : 0.13),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Stack(
            children: [
              Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 6.h),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _ItemVisual(
                        item: widget.item,
                        isPacked: packed,
                        accent: accent,
                      ),
                      SizedBox(height: 5.h),
                      Text(
                        widget.item.name,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: MyString.rubikMedium,
                          fontSize: 9.sp,
                          height: 1.15,
                          color: packed
                              ? colorScheme.onSurface
                              : colorScheme.onSurfaceVariant,
                          fontWeight: packed
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (packed)
                Positioned(
                  top: 4.r,
                  right: 4.r,
                  child: Container(
                    width: 13.r,
                    height: 13.r,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [accent, themeColors.tertiary],
                      ),
                    ),
                    child: Icon(
                      Icons.check,
                      size: 8.5.r,
                      color: isDark ? const Color(0xFF090F20) : Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ItemVisual extends StatelessWidget {
  const _ItemVisual({
    required this.item,
    required this.isPacked,
    required this.accent,
  });

  final PackItem item;
  final bool isPacked;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final themeColors = context.appColors;

    if (item.imagePath != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8.r),
        child: Image.file(
          File(item.imagePath!),
          width: 32.r,
          height: 32.r,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Icon(
            Icons.broken_image_outlined,
            color: colorScheme.onSurfaceVariant,
            size: 22.r,
          ),
        ),
      );
    }
    return ShaderMask(
      shaderCallback: (bounds) => LinearGradient(
        colors: isPacked
            ? [accent, themeColors.tertiary]
            : [
                colorScheme.onSurfaceVariant.withValues(alpha: 0.65),
                colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
              ],
      ).createShader(bounds),
      child: Icon(
        PackItemIcons.resolve(item.iconCodePoint),
        size: 24.r,
        color: Colors.white,
      ),
    );
  }
}
