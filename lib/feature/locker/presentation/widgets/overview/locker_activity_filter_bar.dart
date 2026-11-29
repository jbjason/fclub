import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum LockerTransactionFilter { all, contribution, expense, pending }

/// Compact native iOS segmented filter control for Locker ledger entries.
class LockerActivityFilterBar extends StatelessWidget {
  const LockerActivityFilterBar({
    super.key,
    required this.selected,
    required this.pendingCount,
    required this.onChanged,
  });

  final LockerTransactionFilter selected;
  final int pendingCount;
  final ValueChanged<LockerTransactionFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final themeColors = context.appColors;
    final isDark = themeColors.isDark;

    final segments = <LockerTransactionFilter, Widget>{
      LockerTransactionFilter.all: _SegmentLabel(
        label: 'all'.tr(),
        selected: selected == LockerTransactionFilter.all,
      ),
      LockerTransactionFilter.contribution: _SegmentLabel(
        label: 'locker_transaction_contribution'.tr(),
        selected: selected == LockerTransactionFilter.contribution,
      ),
      LockerTransactionFilter.expense: _SegmentLabel(
        label: 'locker_transaction_expense'.tr(),
        selected: selected == LockerTransactionFilter.expense,
      ),
      if (pendingCount > 0 || selected == LockerTransactionFilter.pending)
        LockerTransactionFilter.pending: _SegmentLabel(
          label: 'locker_status_pending'.tr(),
          selected: selected == LockerTransactionFilter.pending,
          dotColor: themeColors.warning,
        ),
    };

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: isDark ? 0.55 : 0.7),
          width: 0.7,
        ),
      ),
      child: CupertinoSlidingSegmentedControl<LockerTransactionFilter>(
        groupValue: selected,
        backgroundColor: isDark
            ? MyColor.darkSurfaceContainerLow
            : colorScheme.surfaceContainer,
        thumbColor: isDark
            ? MyColor.darkSurfaceContainerHigh
            : colorScheme.surfaceContainerLowest,
        padding: EdgeInsets.all(2.5.r),
        onValueChanged: (value) {
          if (value != null) onChanged(value);
        },
        children: segments,
      ),
    );
  }
}

class _SegmentLabel extends StatelessWidget {
  const _SegmentLabel({
    required this.label,
    required this.selected,
    this.dotColor,
  });

  final String label;
  final bool selected;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.5.h, horizontal: 3.w),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (dotColor != null) ...[
            Container(
              width: 5.r,
              height: 5.r,
              decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
            ),
            SizedBox(width: 3.5.w),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: selected
                    ? colorScheme.onSurface
                    : colorScheme.onSurfaceVariant,
                fontFamily: selected
                    ? MyString.poppinsMedium
                    : MyString.rubikRegular,
                fontSize: 9.5.sp,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
