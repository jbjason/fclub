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
        vertical: compact ? 20.h : 28.h,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LockerOrbitArtwork(
            icon: icon,
            accent: accent,
            size: compact ? 74 : 88,
          ),
          SizedBox(height: (compact ? 12 : 16).h),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontFamily: MyString.poppinsBold,
              fontSize: (compact ? 15 : 17).sp,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
          SizedBox(height: 6.h),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 280.w),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontFamily: MyString.rubikRegular,
                fontSize: 11.5.sp,
                height: 1.45,
              ),
            ),
          ),
          if (onAction != null && actionLabel != null) ...[
            SizedBox(height: 18.h),
            Container(
              decoration: BoxDecoration(
                gradient: themeColors.actionGradient,
                borderRadius: BorderRadius.circular(24.r),
                boxShadow: [
                  BoxShadow(
                    color: themeColors.primary.withValues(
                      alpha: themeColors.isDark ? 0.34 : 0.22,
                    ),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: CupertinoButton(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                minimumSize: Size(0, 38.h),
                borderRadius: BorderRadius.circular(24.r),
                onPressed: onAction,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      CupertinoIcons.refresh,
                      size: 15.r,
                      color: colorScheme.onPrimary,
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      actionLabel!,
                      style: TextStyle(
                        fontFamily: MyString.poppinsMedium,
                        fontSize: 12.sp,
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
