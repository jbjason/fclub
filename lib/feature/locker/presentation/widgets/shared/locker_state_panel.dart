import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/feature/locker/presentation/widgets/shared/locker_orbit_artwork.dart';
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
    final colorScheme = Theme.of(context).colorScheme;
    final themeColors = context.appColors;
    final accent = themeColors.isDark
        ? themeColors.secondary
        : themeColors.primary;

    final body = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 12.w,
        vertical: compact ? 14.h : 20.h,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LockerOrbitArtwork(
            icon: icon,
            accent: accent,
            size: compact ? 54 : 66,
          ),
          SizedBox(height: (compact ? 10 : 12).h),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontFamily: MyString.poppinsBold,
              fontSize: (compact ? 13.5 : 15).sp,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
          SizedBox(height: 5.h),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 270.w),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontFamily: MyString.rubikRegular,
                fontSize: 10.5.sp,
                height: 1.4,
              ),
            ),
          ),
          if (onAction != null && actionLabel != null) ...[
            SizedBox(height: 14.h),
            Container(
              decoration: BoxDecoration(
                gradient: themeColors.actionGradient,
                borderRadius: BorderRadius.circular(20.r),
                boxShadow: [
                  BoxShadow(
                    color: themeColors.primary.withValues(
                      alpha: themeColors.isDark ? 0.30 : 0.20,
                    ),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: CupertinoButton(
                padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 8.h),
                minimumSize: Size(0, 34.h),
                borderRadius: BorderRadius.circular(20.r),
                onPressed: onAction,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      CupertinoIcons.refresh,
                      size: 14.r,
                      color: colorScheme.onPrimary,
                    ),
                    SizedBox(width: 5.w),
                    Text(
                      actionLabel!,
                      style: TextStyle(
                        fontFamily: MyString.poppinsMedium,
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onPrimary,
                      ),
                    ),
                  ],
                ),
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
