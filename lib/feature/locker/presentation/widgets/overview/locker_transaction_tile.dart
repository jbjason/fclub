import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/core/util/currency_formatter.dart';
import 'package:fclub/feature/locker/data/models/locker_participant.dart';
import 'package:fclub/feature/locker/data/models/locker_transaction.dart';
import 'package:fclub/feature/locker/presentation/widgets/locker_card_shell.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LockerTransactionTile extends StatelessWidget {
  const LockerTransactionTile({
    super.key,
    required this.transaction,
    required this.participant,
    required this.canReview,
    required this.isSubmitting,
    required this.onApprove,
    required this.onReject,
  });

  final LockerTransaction transaction;
  final LockerParticipant? participant;
  final bool canReview;
  final bool isSubmitting;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final themeColors = context.appColors;
    final isContribution =
        transaction.type == LockerTransactionType.contribution;
    final accent = isContribution ? themeColors.success : themeColors.danger;
    final typeLabel =
        (isContribution
                ? 'locker_transaction_contribution'
                : 'locker_transaction_expense')
            .tr();
    final dateLabel = DateFormat(
      'd MMM yyyy',
      context.locale.toString(),
    ).format(transaction.submittedAt);

    return Padding(
      padding: EdgeInsets.only(bottom: 7.h),
      child: LockerCardShell(
        accent: accent,
        borderRadius: BorderRadius.circular(15.r),
        padding: EdgeInsets.all(10.5.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                LockerCardIcon(
                  icon: isContribution
                      ? Icons.south_west_rounded
                      : Icons.north_east_rounded,
                  accent: accent,
                  size: 34,
                ),
                SizedBox(width: 9.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        participant?.username ?? 'locker_participant'.tr(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colorScheme.onSurface,
                          fontFamily: MyString.poppinsMedium,
                          fontSize: 11.5.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 1.5.h),
                      Text(
                        '$typeLabel · $dateLabel',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colorScheme.onSurfaceVariant,
                          fontFamily: MyString.rubikRegular,
                          fontSize: 8.8.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 7.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${isContribution ? '+' : '-'}${CurrencyFormatter.format(transaction.amount)}',
                      style: TextStyle(
                        fontFamily: MyString.poppinsBold,
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w800,
                        color: accent,
                      ),
                    ),
                    _StatusLabel(status: transaction.status),
                  ],
                ),
              ],
            ),
            if (transaction.note != null &&
                transaction.note!.trim().isNotEmpty) ...[
              SizedBox(height: 7.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.5.h),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainer.withValues(
                    alpha: themeColors.isDark ? 0.55 : 0.65,
                  ),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  transaction.note!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.84),
                    fontFamily: MyString.rubikRegular,
                    fontSize: 9.sp,
                    height: 1.35,
                  ),
                ),
              ),
            ],
            if (canReview &&
                transaction.status == LockerTransactionStatus.pending) ...[
              Divider(
                height: 14.h,
                color: colorScheme.outline.withValues(alpha: 0.20),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CupertinoButton(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 5.5.h,
                    ),
                    minimumSize: Size(0, 28.h),
                    color: themeColors.danger.withValues(
                      alpha: themeColors.isDark ? 0.16 : 0.10,
                    ),
                    borderRadius: BorderRadius.circular(18.r),
                    onPressed: isSubmitting ? null : onReject,
                    child: Text(
                      'locker_reject'.tr(),
                      style: TextStyle(
                        fontFamily: MyString.poppinsMedium,
                        fontSize: 10.5.sp,
                        fontWeight: FontWeight.w600,
                        color: themeColors.danger,
                      ),
                    ),
                  ),
                  SizedBox(width: 7.w),
                  Container(
                    decoration: BoxDecoration(
                      gradient: isSubmitting
                          ? null
                          : themeColors.actionGradient,
                      color: isSubmitting
                          ? colorScheme.surfaceContainerHighest
                          : null,
                      borderRadius: BorderRadius.circular(18.r),
                    ),
                    child: CupertinoButton(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 5.5.h,
                      ),
                      minimumSize: Size(0, 28.h),
                      borderRadius: BorderRadius.circular(18.r),
                      onPressed: isSubmitting ? null : onApprove,
                      child: Text(
                        'locker_approve'.tr(),
                        style: TextStyle(
                          fontFamily: MyString.poppinsMedium,
                          fontSize: 10.5.sp,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusLabel extends StatelessWidget {
  const _StatusLabel({required this.status});
  final LockerTransactionStatus status;

  @override
  Widget build(BuildContext context) {
    final themeColors = context.appColors;
    final color = switch (status) {
      LockerTransactionStatus.pending => themeColors.warning,
      LockerTransactionStatus.approved => themeColors.success,
      LockerTransactionStatus.rejected => themeColors.danger,
    };
    final label = switch (status) {
      LockerTransactionStatus.pending => 'locker_status_pending'.tr(),
      LockerTransactionStatus.approved => 'locker_status_approved'.tr(),
      LockerTransactionStatus.rejected => 'locker_status_rejected'.tr(),
    };
    return Container(
      margin: EdgeInsets.only(top: 2.5.h),
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: themeColors.isDark ? 0.16 : 0.10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 4.r,
            height: 4.r,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          SizedBox(width: 3.5.w),
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontFamily: MyString.rubikMedium,
              fontSize: 7.2.sp,
              color: color,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}
