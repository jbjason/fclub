import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Pinned iOS-style segmented tab header that stays anchored below the AppBar
/// while [KurbaniEventHero] scrolls out of view.
class KurbaniSegmentedTabHeaderDelegate extends SliverPersistentHeaderDelegate {
  KurbaniSegmentedTabHeaderDelegate({required this.controller});

  final TabController controller;

  static double get preferredHeight => 54.h.clamp(50.0, 62.0);

  @override
  double get minExtent => preferredHeight;

  @override
  double get maxExtent => preferredHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: preferredHeight,
      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 6.h),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: overlapsContent ? .96 : .88),
        border: Border(
          bottom: BorderSide(
            color: overlapsContent
                ? colors.outlineVariant.withValues(alpha: isDark ? .32 : .55)
                : Colors.transparent,
            width: 0.7,
          ),
        ),
      ),
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final currentIndex = controller.index;
          return Container(
            padding: EdgeInsets.all(3.r),
            decoration: BoxDecoration(
              color: isDark
                  ? colors.surfaceContainerHigh
                  : colors.surfaceContainerHighest.withValues(alpha: .65),
              borderRadius: BorderRadius.circular(13.r),
              border: Border.all(
                color: MyColor.primary.withValues(alpha: isDark ? .18 : .12),
              ),
            ),
            child: CupertinoSlidingSegmentedControl<int>(
              groupValue: currentIndex,
              backgroundColor: Colors.transparent,
              thumbColor: isDark
                  ? MyColor.primary
                  : colors.surfaceContainerLowest,
              padding: EdgeInsets.zero,
              children: {
                0: _SegmentLabel(
                  icon: CupertinoIcons.doc_text_fill,
                  label: 'kurbani_tab_expenses'.tr(),
                  selected: currentIndex == 0,
                  isDark: isDark,
                ),
                1: _SegmentLabel(
                  icon: CupertinoIcons.equal_square_fill,
                  label: 'kurbani_tab_settlement'.tr(),
                  selected: currentIndex == 1,
                  isDark: isDark,
                ),
                2: _SegmentLabel(
                  icon: CupertinoIcons.square_grid_2x2_fill,
                  label: 'kurbani_tab_parts'.tr(),
                  selected: currentIndex == 2,
                  isDark: isDark,
                ),
              },
              onValueChanged: (value) {
                if (value != null && value != controller.index) {
                  controller.animateTo(value);
                }
              },
            ),
          );
        },
      ),
    );
  }

  @override
  bool shouldRebuild(covariant KurbaniSegmentedTabHeaderDelegate oldDelegate) {
    return oldDelegate.controller != controller;
  }
}

class _SegmentLabel extends StatelessWidget {
  const _SegmentLabel({
    required this.icon,
    required this.label,
    required this.selected,
    required this.isDark,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final foreground = selected
        ? (isDark ? colors.onPrimary : MyColor.primary)
        : colors.onSurfaceVariant;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 4.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.r, color: foreground),
          SizedBox(width: 4.w),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: MyString.poppinsMedium,
                fontSize: 10.sp,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
