import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/core/util/currency_formatter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TourSpendingOverview extends StatelessWidget {
  const TourSpendingOverview({
    super.key,
    required this.sharedTotal,
    required this.personalTotal,
    required this.personalLoading,
  });

  final double sharedTotal;
  final double personalTotal;
  final bool personalLoading;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.appColors;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: colors.heroDecoration(borderRadius: BorderRadius.circular(22.r)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'tour_spending_overview'.tr(),
            style: TextStyle(
              fontFamily: MyString.poppinsMedium,
              fontSize: 11.sp,
              letterSpacing: 1.1,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 13.h),
          Row(
            children: [
              _Amount(
                label: 'tour_shared_short'.tr(),
                amount: sharedTotal,
                color: colors.secondary,
              ),
              SizedBox(width: 10.w),
              _Amount(
                label: 'tour_personal_short'.tr(),
                amount: personalTotal,
                color: colors.primary,
                loading: personalLoading,
              ),
              SizedBox(width: 10.w),
              _Amount(
                label: 'tour_all_short'.tr(),
                amount: sharedTotal + personalTotal,
                color: colors.warning,
                loading: personalLoading,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Amount extends StatelessWidget {
  const _Amount({
    required this.label,
    required this.amount,
    required this.color,
    this.loading = false,
  });

  final String label;
  final double amount;
  final Color color;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 17.w,
            height: 3.h,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3.r),
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: MyString.poppinsRegular,
              fontSize: 10.sp,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 3.h),
          Text(
            loading ? '…' : CurrencyFormatter.format(amount),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: MyString.poppinsBold,
              fontWeight: FontWeight.w700,
              fontSize: 13.sp,
              color: colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
