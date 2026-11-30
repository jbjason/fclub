import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Shared rounded shell for iOS-style bottom sheets with a visible drag handle.
class AppIosSheetShell extends StatelessWidget {
  const AppIosSheetShell({
    super.key,
    required this.child,
    this.padding,
    this.maxHeightFraction = .9,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double maxHeightFraction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * maxHeightFraction,
      ),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
      ),
      padding: padding ?? EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 18.h),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: colors.outlineVariant,
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
            SizedBox(height: 12.h),
            Flexible(child: child),
          ],
        ),
      ),
    );
  }
}
