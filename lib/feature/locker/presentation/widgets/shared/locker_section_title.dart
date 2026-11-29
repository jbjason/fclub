import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Clean editorial section header matching quran_for_all's AppPremiumSectionTitle:
/// a sleek vertical pill gradient bar paired with bold typography and optional
/// trailing metadata pills.
class LockerSectionTitle extends StatelessWidget {
  const LockerSectionTitle({
    super.key,
    required this.title,
    this.trailing,
    this.accentPair,
  });

  final String title;
  final Widget? trailing;
  final List<Color>? accentPair;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final themeColors = context.appColors;
    final colors =
        accentPair ??
        (themeColors.isDark
            ? [themeColors.secondary, themeColors.tertiary]
            : [themeColors.violetAccent, themeColors.secondary]);

    return Row(
      children: [
        Container(
          width: 4.w,
          height: 20.h,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: colors,
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontFamily: MyString.poppinsBold,
              fontSize: 15.5.sp,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.35,
            ),
          ),
        ),
        if (trailing != null) ...[SizedBox(width: 8.w), trailing!],
      ],
    );
  }
}
