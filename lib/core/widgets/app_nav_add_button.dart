import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppNavAddButton extends StatelessWidget {
  const AppNavAddButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: EdgeInsets.only(right: 10.w),
      child: CupertinoButton(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        minimumSize: Size(36.r, 36.r),
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(12.r),
        onPressed: onPressed,
        child: Icon(
          CupertinoIcons.add,
          size: 20.r,
          color: color,
          semanticLabel: label,
        ),
      ),
    );
  }
}
