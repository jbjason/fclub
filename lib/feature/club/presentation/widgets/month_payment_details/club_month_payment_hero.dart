import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/core/util/currency_formatter.dart';
import 'package:fclub/feature/club/data/model/club_month_summary.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ClubMonthPaymentHero extends StatelessWidget {
  const ClubMonthPaymentHero({
    super.key,
    required this.summary,
    required this.paymentCount,
  });

  final ClubMonthSummary summary;
  final int paymentCount;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final monthLabel = MaterialLocalizations.of(
      context,
    ).formatMonthYear(summary.month);

    return Container(
      margin: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 10.h),
      padding: EdgeInsets.all(15.w),
      decoration: colors.heroDecoration(borderRadius: BorderRadius.circular(22.r)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: colors.heroPillBackground,
                  borderRadius: BorderRadius.circular(30.r),
                  border: Border.all(color: colors.heroPillBorder),
                ),
                child: Text(
                  monthLabel,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontFamily: MyString.poppinsBold,
                    fontSize: 9.5.sp,
                  ),
                ),
              ),
              const Spacer(),
              Icon(
                Icons.receipt_long_rounded,
                color: colorScheme.primary,
                size: 19.r,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            CurrencyFormatter.format(summary.collected),
            style: TextStyle(
              color: colorScheme.onSurface,
              fontFamily: MyString.poppinsBold,
              fontSize: 24.sp,
            ),
          ),
          Text(
            'club_month_collected_target'.tr(
              namedArgs: {'target': CurrencyFormatter.format(summary.target)},
            ),
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontFamily: MyString.rubikRegular,
              fontSize: 10.sp,
            ),
          ),
          SizedBox(height: 11.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(20.r),
            child: LinearProgressIndicator(
              value: summary.progress,
              minHeight: 5.5.h,
              backgroundColor: colors.heroTrackBackground,
              valueColor: AlwaysStoppedAnimation(colors.primary),
            ),
          ),
          SizedBox(height: 11.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 9.h),
            decoration: BoxDecoration(
              color: colors.heroInnerSurface,
              borderRadius: BorderRadius.circular(15.r),
              border: Border.all(color: colors.heroInnerBorder),
            ),
            child: Row(
              children: [
                _metric(
                  context,
                  label: 'club_payment_pending_amount'.tr(),
                  value: CurrencyFormatter.format(summary.pending),
                  valueColor: colors.warning,
                ),
                _divider(colors.heroInnerBorder),
                _metric(
                  context,
                  label: 'club_payment_rejected_amount'.tr(),
                  value: CurrencyFormatter.format(summary.rejected),
                  valueColor: colors.danger,
                ),
                _divider(colors.heroInnerBorder),
                _metric(
                  context,
                  label: 'club_payment_entries'.tr(),
                  value: '$paymentCount',
                  valueColor: colorScheme.onSurface,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _metric(
    BuildContext context, {
    required String label,
    required String value,
    required Color valueColor,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: valueColor,
              fontFamily: MyString.poppinsBold,
              fontSize: 10.5.sp,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontFamily: MyString.rubikRegular,
              fontSize: 8.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider(Color color) => Container(
    width: 1,
    height: 30.h,
    margin: EdgeInsets.symmetric(horizontal: 9.w),
    color: color,
  );
}
