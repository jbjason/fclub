import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum TourExpenseView { all, shared, personal }

class TourExpenseFilter extends StatelessWidget {
  const TourExpenseFilter({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final TourExpenseView selected;
  final ValueChanged<TourExpenseView> onChanged;

  @override
  Widget build(BuildContext context) {
    if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      return SizedBox(
        width: double.infinity,
        child: CupertinoSlidingSegmentedControl<TourExpenseView>(
          groupValue: selected,
          children: {
            for (final view in TourExpenseView.values)
              view: Padding(
                padding: EdgeInsets.symmetric(vertical: 6.h),
                child: Text(_label(view)),
              ),
          },
          onValueChanged: (value) {
            if (value != null) onChanged(value);
          },
        ),
      );
    }
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: TourExpenseView.values.map((view) {
        final active = selected == view;
        final label = _label(view);
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: view == TourExpenseView.personal ? 0 : 7.w,
            ),
            child: Material(
              color: active
                  ? colors.primary.withValues(alpha: .16)
                  : colors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(13.r),
              child: InkWell(
                onTap: () => onChanged(view),
                borderRadius: BorderRadius.circular(13.r),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 9.h),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13.r),
                    border: Border.all(
                      color: active ? colors.primary : colors.outlineVariant,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    label,
                    style: TextStyle(
                      fontFamily: MyString.poppinsMedium,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 11.sp,
                      color: active ? colors.primary : colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  String _label(TourExpenseView view) => switch (view) {
    TourExpenseView.all => 'tour_all_short'.tr(),
    TourExpenseView.shared => 'tour_shared_short'.tr(),
    TourExpenseView.personal => 'tour_personal_short'.tr(),
  };
}
