import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../data/model/pack_session.dart';
import 'shared/pack_card_shell.dart';

class PackHistoryTile extends StatelessWidget {
  const PackHistoryTile({
    super.key,
    required this.session,
    this.onView,
    this.onDelete,
  });

  final PackSession session;
  final VoidCallback? onView;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final themeColors = context.appColors;
    final date = DateFormat('d MMM y  •  h:mm a').format(session.createdAt);
    final badgeAccent = themeColors.isDark
        ? themeColors.secondary
        : themeColors.primary;

    return PackCardShell(
      accent: themeColors.success,
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.fromLTRB(10.w, 10.h, 6.w, 10.h),
      onTap: onView,
      child: Row(
        children: [
          Container(
            width: 38.r,
            height: 38.r,
            decoration: BoxDecoration(
              color: themeColors.success.withValues(
                alpha: themeColors.isDark ? 0.16 : 0.11,
              ),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: themeColors.success.withValues(alpha: 0.26),
              ),
            ),
            child: Icon(
              Icons.verified_rounded,
              color: themeColors.success,
              size: 19.r,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontFamily: MyString.poppinsBold,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  date,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontFamily: MyString.rubikRegular,
                    fontSize: 9.sp,
                  ),
                ),
                SizedBox(height: 5.h),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 7.w,
                    vertical: 2.5.h,
                  ),
                  decoration: BoxDecoration(
                    color: badgeAccent.withValues(
                      alpha: themeColors.isDark ? 0.15 : 0.09,
                    ),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'pack_n_packed'.tr(
                      namedArgs: {'count': '${session.packedCount}'},
                    ),
                    style: TextStyle(
                      color: badgeAccent,
                      fontFamily: MyString.rubikMedium,
                      fontSize: 8.2.sp,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (onDelete != null)
            CupertinoButton(
              padding: EdgeInsets.all(6.r),
              minimumSize: Size(30.r, 30.r),
              onPressed: onDelete,
              child: Icon(
                Icons.delete_outline_rounded,
                size: 18.r,
                color: themeColors.danger,
              ),
            ),
          Icon(
            CupertinoIcons.chevron_right,
            size: 15.r,
            color: colors.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
