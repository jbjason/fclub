import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/core/util/currency_formatter.dart';
import 'package:fclub/feature/tour/data/models/tour_personal_expense.dart';
import 'package:fclub/feature/tour/presentation/extensions/tour_expense_category_extension.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_card_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TourPersonalExpenseTile extends StatelessWidget {
  const TourPersonalExpenseTile({
    super.key,
    required this.expense,
    this.onDelete,
  });

  final TourPersonalExpense expense;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return TourCardShell(
      accent: MyColor.primary,
      margin: EdgeInsets.only(bottom: 10.h),
      borderRadius: BorderRadius.circular(16.r),
      child: Row(
        children: [
          TourCardIcon(
            icon: expense.category.icon,
            accent: MyColor.primary,
            size: 42,
          ),
          SizedBox(width: 11.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: MyString.poppinsMedium,
                    fontWeight: FontWeight.w600,
                    fontSize: 14.sp,
                    color: colors.onSurface,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  expense.note?.isNotEmpty == true
                      ? expense.note!
                      : 'tour_private_badge'.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: MyString.poppinsRegular,
                    fontSize: 11.sp,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 6.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                CurrencyFormatter.format(expense.amount),
                style: TextStyle(
                  fontFamily: MyString.poppinsBold,
                  fontWeight: FontWeight.w700,
                  fontSize: 14.sp,
                  color: colors.onSurface,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                'tour_private_badge'.tr(),
                style: TextStyle(
                  fontFamily: MyString.poppinsMedium,
                  fontSize: 10.sp,
                  color: MyColor.primary,
                ),
              ),
            ],
          ),
          if (onDelete != null)
            IconButton(
              tooltip: 'delete'.tr(),
              onPressed: onDelete,
              icon: Icon(
                Icons.delete_outline_rounded,
                color: colors.error,
                size: 19.r,
              ),
            ),
        ],
      ),
    );
  }
}
