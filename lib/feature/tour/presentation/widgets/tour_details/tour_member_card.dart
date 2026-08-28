import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/core/util/currency_formatter.dart';
import 'package:fclub/feature/tour/data/models/tour_member_balance.dart';
import 'package:fclub/feature/tour/data/models/tour_participant.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_card_shell.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_member_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TourMemberCard extends StatelessWidget {
  const TourMemberCard({
    super.key,
    required this.member,
    required this.balance,
    this.onTap,
  });

  final TourParticipant member;
  final TourMemberBalance balance;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final net = balance.netBalance;
    final isSettled = net.abs() < 0.5;
    final badgeColor = isSettled
        ? colorScheme.onSurfaceVariant
        : net > 0
        ? MyColor.success
        : MyColor.error;
    final badgeLabel = isSettled
        ? 'Settled'
        : net > 0
        ? 'Gets back ${CurrencyFormatter.format(net)}'
        : 'Owes ${CurrencyFormatter.format(net.abs())}';

    return TourCardShell(
      accent: MyColor.primary,
      margin: EdgeInsets.only(bottom: 10.h),
      borderRadius: BorderRadius.circular(14.r),
      onTap: onTap,
      child: Row(
        children: [
          TourMemberAvatar(
            name: member.name,
            colorIndex: member.avatarColorIndex,
            profilePic: member.profilePic,
            radius: 20.r,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.name,
                  style: TextStyle(
                    fontFamily: MyString.poppinsMedium,
                    fontWeight: FontWeight.w600,
                    fontSize: 14.sp,
                    color: colorScheme.onSurface,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Paid to manager: ${CurrencyFormatter.format(member.paidToManager)}',
                  style: TextStyle(
                    fontFamily: MyString.poppinsRegular,
                    fontSize: 11.sp,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Text(
              badgeLabel,
              style: TextStyle(
                fontFamily: MyString.poppinsBold,
                fontWeight: FontWeight.w700,
                fontSize: 11.sp,
                color: badgeColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
