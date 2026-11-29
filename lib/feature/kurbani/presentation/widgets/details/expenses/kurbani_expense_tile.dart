import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/core/util/currency_formatter.dart';
import 'package:fclub/feature/kurbani/data/models/kurbani_expense.dart';
import 'package:fclub/feature/kurbani/data/models/kurbani_participant.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/shared/kurbani_card_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class KurbaniExpenseTile extends StatelessWidget {
  const KurbaniExpenseTile({
    super.key,
    required this.expense,
    required this.participants,
    this.onDelete,
  });

  final KurbaniExpense expense;
  final List<KurbaniParticipant> participants;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final payer = _payerName();
    final card = KurbaniCardShell(
      accent: MyColor.secondary,
      borderRadius: BorderRadius.circular(18.r),
      padding: EdgeInsets.all(11.w),
      child: Row(
        children: [
          Container(
            width: 38.r,
            height: 38.r,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [MyColor.secondary, MyColor.primary],
              ),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.receipt_long_rounded,
              color: Colors.white,
              size: 19.r,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: MyString.poppinsBold,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'kurbani_paid_by'.tr(namedArgs: {'name': payer}),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontFamily: MyString.rubikRegular,
                    fontSize: 9.sp,
                  ),
                ),
                SizedBox(height: 1.5.h),
                Text(
                  DateFormat.yMMMd(
                    context.locale.toString(),
                  ).format(expense.createdAt),
                  style: TextStyle(
                    color: colors.outline,
                    fontFamily: MyString.rubikRegular,
                    fontSize: 8.sp,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            CurrencyFormatter.format(expense.amount),
            style: TextStyle(
              color: MyColor.secondary,
              fontFamily: MyString.poppinsBold,
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
    if (onDelete == null) return card;
    return Dismissible(
      key: ValueKey(expense.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text('kurbani_delete_expense_title'.tr()),
          content: Text('kurbani_delete_expense_message'.tr()),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text('cancel'.tr()),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: MyColor.error),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text('delete'.tr()),
            ),
          ],
        ),
      ),
      onDismissed: (_) => onDelete?.call(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 22),
        decoration: BoxDecoration(
          color: MyColor.error,
          borderRadius: BorderRadius.circular(22),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      child: card,
    );
  }

  String _payerName() {
    if (expense.paidByAllMembers) return 'kurbani_all_members_shared'.tr();
    for (final participant in participants) {
      if (participant.id == expense.paidByMemberId) return participant.username;
    }
    return expense.paidByMemberId ?? '';
  }
}
