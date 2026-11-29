import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Compact iOS-style pagination footer for Locker transaction lists.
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
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(top: 6.h, bottom: 12.h),
      child: Column(
        children: [
          Text(
            'locker_showing_count'.tr(
              namedArgs: {'shown': '$shownCount', 'total': '$totalCount'},
            ),
            style: TextStyle(
              fontFamily: MyString.rubikRegular,
              fontSize: 9.5.sp,
              color: colors.onSurfaceVariant,
            ),
          ),
          if (hasMore) ...[
            SizedBox(height: 8.h),
            CupertinoButton(
              key: const ValueKey('locker-load-more-button'),
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 8.h),
              minimumSize: Size(0, 34.h),
              color: MyColor.secondary.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(20.r),
              onPressed: onLoadMore,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    CupertinoIcons.chevron_down_circle_fill,
                    size: 15.r,
                    color: MyColor.secondary,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    'club_load_more'.tr(),
                    style: TextStyle(
                      fontFamily: MyString.poppinsMedium,
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w600,
                      color: MyColor.secondary,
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
