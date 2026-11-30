import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/core/widgets/app_ios_sheet_shell.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_cost_action_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

Future<void> showTourCostActionSheet(
  BuildContext context, {
  required bool canManageShared,
  required VoidCallback onAddExpense,
  required VoidCallback onAddPersonalExpense,
  required VoidCallback onAddExtraPayment,
}) => showModalBottomSheet<void>(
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

class TourCostActionSheet extends StatelessWidget {
  const TourCostActionSheet({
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

  void _select(BuildContext context, VoidCallback action) {
    Navigator.of(context).pop();
    action();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AppIosSheetShell(
      child: Scrollbar(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 8.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(18.w),
                decoration: context.appColors.heroDecoration(
                  borderRadius: BorderRadius.circular(22.r),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'tour_record_eyebrow'.tr(),
                            style: TextStyle(
                              fontFamily: MyString.poppinsMedium,
                              fontSize: 10.sp,
                              letterSpacing: 1.5,
                              color: colors.primary,
                            ),
                          ),
                          SizedBox(height: 5.h),
                          Text(
                            'tour_record_title'.tr(),
                            style: TextStyle(
                              fontFamily: MyString.poppinsBold,
                              fontWeight: FontWeight.w700,
                              fontSize: 20.sp,
                              color: colors.onSurface,
                            ),
                          ),
                          Text(
                            'tour_record_subtitle'.tr(),
                            style: TextStyle(
                              fontFamily: MyString.poppinsRegular,
                              fontSize: 11.sp,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.luggage_rounded,
                      color: colors.primary.withValues(alpha: .75),
                      size: 44.r,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),
              if (canManageShared) ...[
                TourCostActionTile(
                  icon: Icons.groups_rounded,
                  title: 'tour_shared_expense'.tr(),
                  description: 'tour_shared_expense_hint'.tr(),
                  accent: MyColor.secondary,
                  onTap: () => _select(context, onAddExpense),
                ),
                SizedBox(height: 10.h),
              ],
              TourCostActionTile(
                icon: Icons.shopping_bag_rounded,
                title: 'tour_personal_purchase'.tr(),
                description: 'tour_personal_purchase_hint'.tr(),
                accent: MyColor.primary,
                onTap: () => _select(context, onAddPersonalExpense),
              ),
              if (canManageShared) ...[
                SizedBox(height: 10.h),
                TourCostActionTile(
                  icon: Icons.account_balance_wallet_rounded,
                  title: 'tour_add_extra_payment'.tr(),
                  description: 'tour_extra_payment_hint'.tr(),
                  accent: MyColor.success,
                  onTap: () => _select(context, onAddExtraPayment),
                ),
              ],
              SizedBox(height: 8.h),
            ],
          ),
        ),
      ),
    );
  }
}
