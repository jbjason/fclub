import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Compact editorial section header with vertical gradient pill accent bar.
class PackSectionHeader extends StatelessWidget {
  const PackSectionHeader({
    super.key,
    required this.title,
    this.trailingLabel,
    this.onTrailingTap,
  });

  final String title;
  final String? trailingLabel;
  final VoidCallback? onTrailingTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final themeColors = context.appColors;
    final barColors = themeColors.isDark
        ? [themeColors.secondary, themeColors.tertiary]
        : [themeColors.violetAccent, themeColors.secondary];
    final trailingColor = themeColors.isDark
        ? themeColors.secondary
        : themeColors.primary;

    return Row(
      children: [
        Container(
          width: 3.5.w,
          height: 16.h,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: barColors,
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontFamily: MyString.poppinsBold,
              fontSize: 13.5.sp,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.25,
            ),
          ),
        ),
        if (trailingLabel != null) ...[
          SizedBox(width: 6.w),
          CupertinoButton(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            minimumSize: Size(0, 26.h),
            color: trailingColor.withValues(
              alpha: themeColors.isDark ? 0.14 : 0.08,
            ),
            borderRadius: BorderRadius.circular(999),
            onPressed: onTrailingTap,
            child: Text(
              trailingLabel!,
              style: TextStyle(
                color: trailingColor,
                fontFamily: MyString.rubikMedium,
                fontSize: 9.5.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
