import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Compact iOS pagination footer for Locker transaction lists.
class LockerPaginationFooter extends StatelessWidget {
  const LockerPaginationFooter({
    super.key,
    required this.shownCount,
    required this.totalCount,
    required this.onLoadMore,
  });

  final int shownCount;
  final int totalCount;
  final VoidCallback onLoadMore;

  bool get hasMore => shownCount < totalCount;

  @override
  Widget build(BuildContext context) {
    if (totalCount == 0) return const SizedBox.shrink();
    final colorScheme = Theme.of(context).colorScheme;
    final themeColors = context.appColors;
    final accent = themeColors.isDark
        ? themeColors.secondary
        : themeColors.primary;

    return Padding(
      padding: EdgeInsets.only(top: 10.h, bottom: 16.h),
      child: Column(
        children: [
          Text(
            'locker_showing_count'.tr(
              namedArgs: {'shown': '$shownCount', 'total': '$totalCount'},
            ),
            style: TextStyle(
              fontFamily: MyString.rubikRegular,
              fontSize: 10.sp,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          if (hasMore) ...[
            SizedBox(height: 10.h),
            CupertinoButton(
              key: const ValueKey('locker-load-more-button'),
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 9.h),
              minimumSize: Size(0, 36.h),
              color: accent.withValues(alpha: themeColors.isDark ? 0.16 : 0.10),
              borderRadius: BorderRadius.circular(24.r),
              onPressed: onLoadMore,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    CupertinoIcons.chevron_down_circle,
                    size: 15.r,
                    color: accent,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    'club_load_more'.tr(),
                    style: TextStyle(
                      fontFamily: MyString.poppinsMedium,
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w600,
                      color: accent,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
