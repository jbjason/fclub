import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/core/util/currency_formatter.dart';
import 'package:fclub/feature/kurbani/data/models/kurbani_member_balance.dart';
import 'package:fclub/feature/kurbani/data/models/kurbani_participant.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/shared/kurbani_avatar.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/shared/kurbani_card_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class KurbaniBalanceTile extends StatelessWidget {
  const KurbaniBalanceTile({
    super.key,
    required this.balance,
    required this.participant,
  });

  final KurbaniMemberBalance balance;
  final KurbaniParticipant? participant;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accent = balance.isOwedByGroup
        ? MyColor.success
        : balance.owesGroup
        ? MyColor.error
        : MyColor.warning;
    final label = balance.isOwedByGroup
        ? 'kurbani_gets'.tr(
            namedArgs: {'amount': CurrencyFormatter.format(balance.net)},
          )
        : balance.owesGroup
        ? 'kurbani_owes'.tr(
            namedArgs: {'amount': CurrencyFormatter.format(balance.net.abs())},
          )
        : 'kurbani_settled'.tr();
    return KurbaniCardShell(
      accent: accent,
      borderRadius: BorderRadius.circular(18.r),
      padding: EdgeInsets.all(11.w),
      child: Row(
        children: [
          KurbaniAvatar(
            id: balance.memberId,
            name: balance.memberName,
            photoUrl: participant?.profilePic ?? '',
            size: 38.r,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  balance.memberName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: MyString.poppinsBold,
                    fontSize: 12.sp,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'kurbani_member_credit'.tr(
                    namedArgs: {
                      'contribution': CurrencyFormatter.format(
                        balance.contributed,
                      ),
                      'expenses': CurrencyFormatter.format(
                        balance.paidExpenses,
                      ),
                    },
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontFamily: MyString.rubikRegular,
                    fontSize: 8.5.sp,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(30.r),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: accent,
                fontFamily: MyString.rubikMedium,
                fontSize: 8.5.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
