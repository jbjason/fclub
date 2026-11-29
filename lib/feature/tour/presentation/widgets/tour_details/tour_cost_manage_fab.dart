import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_cost_action_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TourCostManageFab extends StatelessWidget {
  const TourCostManageFab({
    super.key,
    required this.canManageShared,
    required this.onAddExpense,
    required this.onAddPersonalExpense,
    required this.onAddExtraPayment,
  });

  final bool canManageShared;
  final VoidCallback onAddExpense;
  final VoidCallback onAddPersonalExpense;
  final VoidCallback onAddExtraPayment;

  void _open(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: .62),
      builder: (_) => TourCostActionSheet(
        canManageShared: canManageShared,
        onAddExpense: onAddExpense,
        onAddPersonalExpense: onAddPersonalExpense,
        onAddExtraPayment: onAddExtraPayment,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _open(context),
        borderRadius: BorderRadius.circular(28.r),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28.r),
            gradient: context.appColors.actionGradient,
            boxShadow: [
              BoxShadow(
                color: context.appColors.primary.withValues(alpha: .32),
                blurRadius: 20.r,
                offset: Offset(0, 8.h),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 14.h),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add_rounded, color: Colors.white, size: 23.r),
                SizedBox(width: 7.w),
                Text(
                  'tour_add_record'.tr(),
                  style: TextStyle(
                    fontFamily: MyString.poppinsBold,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.sp,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
