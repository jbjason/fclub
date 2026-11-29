import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TourOverviewHeader extends StatelessWidget {
  const TourOverviewHeader({
    super.key,
    required this.projectName,
    required this.eventCount,
    required this.hasActiveEvent,
  });

  final String projectName;
  final int eventCount;
  final bool hasActiveEvent;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.appColors;

    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: colors.heroDecoration(borderRadius: BorderRadius.circular(24.r)),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(13.r),
            decoration: BoxDecoration(
              color: colors.heroPillBackground,
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(color: colors.heroPillBorder),
            ),
            child: Icon(
              Icons.public_rounded,
              color: colorScheme.primary,
              size: 30,
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  projectName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontFamily: MyString.poppinsBold,
                    fontSize: 18.sp,
                  ),
                ),
                Text(
                  '$eventCount ${'tour_adventures'.tr()} · ${hasActiveEvent ? 'in_progress'.tr() : 'tour_ready_to_go'.tr()}',
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontFamily: MyString.rubikRegular,
                    fontSize: 11.sp,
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
