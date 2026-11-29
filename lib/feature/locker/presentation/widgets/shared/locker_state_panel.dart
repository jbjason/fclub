import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LockerStatePanel extends StatelessWidget {
  const LockerStatePanel({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final body = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 12.w,
        vertical: compact ? 18.h : 24.h,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: (compact ? 52 : 60).r,
            height: (compact ? 52 : 60).r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  MyColor.secondary.withValues(alpha: .2),
                  MyColor.primary.withValues(alpha: .08),
                ],
              ),
              border: Border.all(
                color: MyColor.secondary.withValues(alpha: .16),
              ),
            ),
            child: Icon(
              icon,
              size: (compact ? 24 : 28).r,
              color: MyColor.secondary,
            ),
          ),
          SizedBox(height: (compact ? 12 : 14).h),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurface,
              fontFamily: MyString.poppinsBold,
              fontSize: (compact ? 15 : 16).sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontFamily: MyString.rubikRegular,
              fontSize: 11.sp,
              height: 1.4,
            ),
          ),
          if (onAction != null && actionLabel != null) ...[
            SizedBox(height: 14.h),
            CupertinoButton(
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 9.h),
              minimumSize: Size(0, 36.h),
              color: MyColor.secondary.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(20.r),
              onPressed: onAction,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    CupertinoIcons.refresh,
                    size: 15.r,
                    color: MyColor.secondary,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    actionLabel!,
                    style: TextStyle(
                      fontFamily: MyString.poppinsMedium,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: MyColor.secondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );

    if (compact) return body;
    return Center(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        child: body,
      ),
    );
  }
}
