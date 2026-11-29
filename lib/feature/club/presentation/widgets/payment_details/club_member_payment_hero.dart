import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/core/util/currency_formatter.dart';
import 'package:fclub/feature/club/data/model/club_member_payment_summary.dart';
import 'package:fclub/feature/club/presentation/widgets/club_member_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ClubMemberPaymentHero extends StatelessWidget {
  const ClubMemberPaymentHero({
    super.key,
    required this.userId,
    required this.name,
    required this.email,
    required this.summary,
  });

  final String userId;
  final String name;
  final String email;
  final ClubMemberPaymentSummary summary;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.appColors;

    return Container(
      margin: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 10.h),
      padding: EdgeInsets.all(15.w),
      decoration: colors.heroDecoration(borderRadius: BorderRadius.circular(22.r)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(2.r),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.heroInnerSurface,
                  border: Border.all(color: colors.heroPillBorder),
                ),
                child: ClubMemberAvatar(
                  name: name,
                  colorIndex: userId.hashCode.abs(),
                  radius: 21.r,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontFamily: MyString.poppinsBold,
                        fontSize: 15.sp,
                      ),
                    ),
                    if (email.isNotEmpty)
                      Text(
                        email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colorScheme.onSurfaceVariant,
                          fontFamily: MyString.rubikRegular,
                          fontSize: 9.5.sp,
                        ),
                      ),
                  ],
                ),
              ),
              Icon(
                Icons.account_balance_wallet_rounded,
                color: colorScheme.primary,
                size: 20.r,
              ),
            ],
          ),
          SizedBox(height: 13.h),
          Text(
            CurrencyFormatter.format(summary.totalPaid),
            style: TextStyle(
              color: colorScheme.onSurface,
              fontFamily: MyString.poppinsBold,
              fontSize: 24.sp,
            ),
          ),
          Text(
            'club_payment_total_paid'.tr(),
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontFamily: MyString.rubikRegular,
              fontSize: 10.sp,
            ),
          ),
          SizedBox(height: 12.h),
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
                  value: CurrencyFormatter.format(summary.totalPending),
                  valueColor: colors.warning,
                ),
                _divider(colors.heroInnerBorder),
                _metric(
                  context,
                  label: 'club_payment_rejected_amount'.tr(),
                  value: CurrencyFormatter.format(summary.totalRejected),
                  valueColor: colors.danger,
                ),
                _divider(colors.heroInnerBorder),
                _metric(
                  context,
                  label: 'club_payment_entries'.tr(),
                  value: '${summary.entryCount}',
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
