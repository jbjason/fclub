import 'dart:io';

import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../data/model/pack_item.dart';
import '../../data/pack_item_icons.dart';

/// Compact checklist row used in return-verify mode.
class PackChecklistTile extends StatelessWidget {
  const PackChecklistTile({
    required this.item,
    required this.onToggle,
    super.key,
  });

  final PackItem item;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final checked = item.isCheckedBack;
    final colorScheme = Theme.of(context).colorScheme;
    final themeColors = context.appColors;
    final isDark = themeColors.isDark;
    final accent = isDark ? themeColors.tertiary : themeColors.secondary;
    final baseSurface = isDark
        ? MyColor.darkSurfaceContainerHigh
        : colorScheme.surfaceContainerLowest;
    final radius = BorderRadius.circular(14.r);

    return GestureDetector(
      onTap: onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: EdgeInsets.only(bottom: 7.h),
        padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 9.h),
        decoration: BoxDecoration(
          borderRadius: radius,
          color: checked ? null : baseSurface,
          gradient: checked
              ? LinearGradient(
                  colors: [
                    Color.lerp(baseSurface, accent, isDark ? 0.22 : 0.10)!,
                    baseSurface,
                  ],
                )
              : null,
          border: Border.all(
            color: checked
                ? accent.withValues(alpha: isDark ? 0.55 : 0.42)
                : colorScheme.outlineVariant.withValues(alpha: 0.48),
            width: checked ? 1.2 : 0.8,
          ),
          boxShadow: checked
              ? [
                  BoxShadow(
                    color: accent.withValues(alpha: isDark ? 0.18 : 0.10),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            _TileVisual(item: item, checked: checked, accent: accent),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                item.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: MyString.rubikMedium,
                  fontSize: 12.sp,
                  fontWeight: checked ? FontWeight.w700 : FontWeight.w500,
                  color: checked
                      ? colorScheme.onSurface
                      : colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            SizedBox(width: 8.w),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 22.r,
              height: 22.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: checked
                    ? LinearGradient(colors: [accent, themeColors.primary])
                    : null,
                border: checked
                    ? null
                    : Border.all(color: colorScheme.outlineVariant, width: 1.4),
              ),
              child: checked
                  ? Icon(Icons.check_rounded, color: Colors.white, size: 13.r)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _TileVisual extends StatelessWidget {
  const _TileVisual({
    required this.item,
    required this.checked,
    required this.accent,
  });

  final PackItem item;
  final bool checked;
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
          width: 28.r,
          height: 28.r,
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
        colors: checked
            ? [accent, themeColors.primary]
            : [
                colorScheme.onSurfaceVariant.withValues(alpha: 0.65),
                colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
              ],
      ).createShader(bounds),
      child: Icon(
        PackItemIcons.resolve(item.iconCodePoint),
        size: 22.r,
        color: Colors.white,
      ),
    );
  }
}
