import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class KurbaniAnimalWeightCard extends StatelessWidget {
  const KurbaniAnimalWeightCard({
    super.key,
    required this.totalWeight,
    required this.partCount,
    required this.assignedCount,
  });

  final double totalWeight;
  final int partCount;
  final int assignedCount;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.appColors;

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: colors.heroDecoration(
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        children: [
          Container(
            width: 44.r,
            height: 44.r,
            decoration: BoxDecoration(
              color: colors.heroPillBackground,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: colors.heroPillBorder),
            ),
            child: Icon(
              Icons.scale_rounded,
              color: colorScheme.primary,
              size: 22.r,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'kurbani_total_weight'.tr(),
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontFamily: MyString.rubikMedium,
                    fontSize: 9.5.sp,
                  ),
                ),
                Text(
                  'kurbani_weight_value'.tr(
                    namedArgs: {'weight': totalWeight.toStringAsFixed(1)},
                  ),
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontFamily: MyString.poppinsBold,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'kurbani_parts_count'.tr(namedArgs: {'count': '$partCount'}),
                style: TextStyle(
                  color: colors.warning,
                  fontFamily: MyString.rubikMedium,
                  fontSize: 9.5.sp,
                ),
              ),
              SizedBox(height: 3.h),
              Text(
                'kurbani_assigned_count'.tr(
                  namedArgs: {'count': '$assignedCount'},
                ),
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontFamily: MyString.rubikRegular,
                  fontSize: 8.5.sp,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
