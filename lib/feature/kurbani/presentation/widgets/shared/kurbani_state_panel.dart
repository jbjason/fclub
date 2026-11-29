import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/shared/kurbani_card_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class KurbaniStatePanel extends StatelessWidget {
  const KurbaniStatePanel({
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
    final appColors = context.appColors;
    final card = KurbaniCardShell(
      accent: MyColor.primary,
      padding: EdgeInsets.all(compact ? 16.w : 22.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: compact ? 48.r : 58.r,
            height: compact ? 48.r : 58.r,
            decoration: BoxDecoration(
              gradient: appColors.heroGradient,
              border: Border.all(color: appColors.heroBorder),
              borderRadius: BorderRadius.circular(compact ? 16.r : 20.r),
            ),
            child: Icon(
              icon,
              color: colors.primary,
              size: compact ? 24.r : 28.r,
            ),
          ),
          SizedBox(height: compact ? 11.h : 15.h),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: MyString.poppinsBold,
              fontSize: compact ? 14.sp : 16.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 5.h),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontFamily: MyString.rubikRegular,
              fontSize: 10.5.sp,
              height: 1.4,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            SizedBox(height: 16.h),
            FilledButton.icon(
              onPressed: onAction,
              icon: Icon(Icons.refresh_rounded, size: 17.r),
              label: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );

    if (compact) return card;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 20.h),
        child: card,
      ),
    );
  }
}
