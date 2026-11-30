import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TourSectionControl extends StatelessWidget {
  const TourSectionControl({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 6.h, 12.w, 6.h),
      child: CupertinoSlidingSegmentedControl<int>(
        groupValue: selected,
        onValueChanged: (value) {
          if (value != null) onChanged(value);
        },
        backgroundColor: colors.surfaceContainer,
        thumbColor: colors.surfaceContainerLowest,
        children: {
          0: _label('expenses'.tr(), colors),
          1: _label('payments'.tr(), colors),
          2: _label('members'.tr(), colors),
        },
      ),
    );
  }

  Widget _label(String value, ColorScheme colors) => Padding(
    padding: EdgeInsets.symmetric(vertical: 7.h),
    child: Text(
      value,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontFamily: MyString.poppinsMedium,
        fontSize: 11.sp,
        color: colors.onSurface,
      ),
    ),
  );
}
