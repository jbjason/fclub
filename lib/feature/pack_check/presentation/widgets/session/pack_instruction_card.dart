import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../shared/pack_card_shell.dart';

class PackInstructionCard extends StatelessWidget {
  const PackInstructionCard({super.key, required this.isCheckMode});

  final bool isCheckMode;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final themeColors = context.appColors;
    final accent = isCheckMode ? themeColors.secondary : themeColors.primary;

    return PackCardShell(
      accent: accent,
      borderRadius: BorderRadius.circular(14.r),
      padding: EdgeInsets.all(10.w),
      child: Row(
        children: [
          Container(
            width: 34.r,
            height: 34.r,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: themeColors.isDark ? 0.16 : 0.11),
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(color: accent.withValues(alpha: 0.24)),
            ),
            child: Icon(
              isCheckMode ? Icons.fact_check_outlined : Icons.touch_app_rounded,
              color: accent,
              size: 18.r,
            ),
          ),
          SizedBox(width: 9.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isCheckMode
                      ? 'pack_check_heading'.tr()
                      : 'pack_pack_heading'.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontFamily: MyString.poppinsBold,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 1.5.h),
                Text(
                  isCheckMode
                      ? 'pack_verify_description'.tr()
                      : 'pack_select_description'.tr(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontFamily: MyString.rubikRegular,
                    fontSize: 9.sp,
                    height: 1.32,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
