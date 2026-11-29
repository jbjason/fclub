import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/core/util/currency_formatter.dart';
import 'package:fclub/feature/kurbani/data/models/kurbani_summary.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class KurbaniSettlementOverview extends StatelessWidget {
  const KurbaniSettlementOverview({super.key, required this.summary});

  final KurbaniSummary summary;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final accent = summary.isDeficit ? colors.danger : colors.success;

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accent.withValues(alpha: colors.isDark ? .22 : .12),
            colors.heroEnd,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: accent.withValues(alpha: colors.isDark ? .34 : .22),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42.r,
            height: 42.r,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: .15),
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Icon(
              summary.isDeficit
                  ? Icons.south_east_rounded
                  : Icons.north_east_rounded,
              color: accent,
              size: 20.r,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  summary.isDeficit
                      ? 'kurbani_pool_deficit'.tr()
                      : 'kurbani_pool_surplus'.tr(),
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontFamily: MyString.rubikMedium,
                    fontSize: 9.5.sp,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  CurrencyFormatter.format(summary.balance.abs()),
                  style: TextStyle(
                    color: accent,
                    fontFamily: MyString.poppinsBold,
                    fontSize: 19.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'kurbani_settlement_explainer'.tr(),
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontFamily: MyString.rubikRegular,
                    fontSize: 8.5.sp,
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
