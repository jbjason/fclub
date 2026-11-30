import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/feature/pack_check/data/model/pack_session.dart';
import 'package:fclub/feature/pack_check/presentation/widgets/shared/pack_gradient_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PackHistoryHero extends StatelessWidget {
  const PackHistoryHero({
    super.key,
    required this.activeSession,
    required this.completedCount,
  });

  final PackSession? activeSession;
  final int completedCount;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hasActive = activeSession != null;

    return PackGradientBanner(
      gradient: PackGradientBanner.defaultHeroGradient(colors),
      padding: EdgeInsets.all(13.w),
      borderRadius: 20.r,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 38.r,
                height: 38.r,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.22),
                  ),
                ),
                child: Icon(
                  Icons.luggage_rounded,
                  color: Colors.white,
                  size: 20.r,
                ),
              ),
              SizedBox(width: 8.w),
              Flexible(
                child: _HeroPill(
                  icon: hasActive
                      ? Icons.bolt_rounded
                      : Icons.auto_awesome_rounded,
                  text: (hasActive ? 'pack_active_status' : 'history').tr(),
                  dotColor: hasActive
                      ? const Color(0xFF34D399)
                      : const Color(0xFFE5C46F),
                ),
              ),
            ],
          ),
          SizedBox(height: 11.h),
          Text(
            'pack_feature_subtitle'.tr().toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: const Color(0xFFE5C46F),
              fontFamily: MyString.rubikMedium,
              fontSize: 8.sp,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.15,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            'pack_feature_title'.tr(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white,
              fontFamily: MyString.poppinsBold,
              fontSize: 21.sp,
              fontWeight: FontWeight.w800,
              height: 1.12,
            ),
          ),
          SizedBox(height: 11.h),
          Row(
            children: [
              _HeroStat(
                value: hasActive ? '1' : '0',
                label: 'pack_active_status'.tr(),
              ),
              SizedBox(width: 8.w),
              _HeroStat(value: '$completedCount', label: 'history'.tr()),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroPill extends StatelessWidget {
  const _HeroPill({
    required this.icon,
    required this.text,
    required this.dotColor,
  });

  final IconData icon;
  final String text;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.r, color: dotColor),
          SizedBox(width: 4.w),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontFamily: MyString.rubikMedium,
                fontSize: 8.2.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 7.h),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.11),
          borderRadius: BorderRadius.circular(13.r),
          border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        ),
        child: Row(
          children: [
            Text(
              value,
              style: TextStyle(
                color: Colors.white,
                fontFamily: MyString.poppinsBold,
                fontSize: 16.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(width: 7.w),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.78),
                  fontFamily: MyString.rubikRegular,
                  fontSize: 9.sp,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
