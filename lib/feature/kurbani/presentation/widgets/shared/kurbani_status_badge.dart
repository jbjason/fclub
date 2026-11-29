import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/feature/kurbani/data/models/kurbani_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class KurbaniStatusBadge extends StatelessWidget {
  const KurbaniStatusBadge({super.key, required this.status});

  final KurbaniEventStatus status;

  @override
  Widget build(BuildContext context) {
    final active = status == KurbaniEventStatus.active;
    final color = active ? MyColor.success : MyColor.primary;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(30.r),
        border: Border.all(color: color.withValues(alpha: .25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5.5.r,
            height: 5.5.r,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          SizedBox(width: 4.5.w),
          Text(
            (active ? 'kurbani_status_active' : 'kurbani_status_completed')
                .tr(),
            style: TextStyle(
              color: color,
              fontFamily: MyString.rubikMedium,
              fontSize: 8.5.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
