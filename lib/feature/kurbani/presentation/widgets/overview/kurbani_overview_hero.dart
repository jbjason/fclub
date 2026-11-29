import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/feature/kurbani/data/models/kurbani_event.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class KurbaniOverviewHero extends StatelessWidget {
  const KurbaniOverviewHero({
    super.key,
    required this.projectName,
    required this.activeEvent,
    required this.completedCount,
  });

  final String projectName;
  final KurbaniEvent? activeEvent;
  final int completedCount;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.appColors;

    return Container(
      padding: EdgeInsets.all(15.w),
      decoration: colors.heroDecoration(
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20.r,
            top: -24.r,
            child: Icon(
              Icons.nightlight_round,
              size: 102.r,
              color: colors.primary.withValues(alpha: colors.isDark ? .12 : .07),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42.r,
                    height: 42.r,
                    decoration: BoxDecoration(
                      color: colors.heroPillBackground,
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(color: colors.heroPillBorder),
                    ),
                    child: Icon(
                      Icons.nightlight_round,
                      color: colorScheme.primary,
                      size: 22.r,
                    ),
                  ),
                  const Spacer(),
                  _HeroPill(
                    icon: CupertinoIcons.sparkles,
                    text: 'kurbani_eid'.tr(),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Text(
                'kurbani_overview_kicker'.tr(),
                style: TextStyle(
                  color: colorScheme.primary,
                  fontFamily: MyString.rubikMedium,
                  fontSize: 8.sp,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
              SizedBox(height: 3.h),
              Text(
                projectName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontFamily: MyString.poppinsBold,
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w800,
                  height: 1.12,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                activeEvent == null
                    ? 'kurbani_overview_no_active'.tr()
                    : 'kurbani_overview_active'.tr(
                        namedArgs: {'name': activeEvent!.name},
                      ),
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontFamily: MyString.rubikRegular,
                  fontSize: 10.sp,
                  height: 1.35,
                ),
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  _HeroStat(
                    value: activeEvent == null ? '0' : '1',
                    label: 'kurbani_active_label'.tr(),
                  ),
                  SizedBox(width: 8.w),
                  _HeroStat(
                    value: '$completedCount',
                    label: 'kurbani_completed_label'.tr(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroPill extends StatelessWidget {
  const _HeroPill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.appColors;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: colors.heroPillBackground,
        borderRadius: BorderRadius.circular(30.r),
        border: Border.all(color: colors.heroPillBorder),
      ),
      child: Row(
        children: [
          Icon(icon, size: 11.r, color: colorScheme.primary),
          SizedBox(width: 4.w),
          Text(
            text,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontFamily: MyString.rubikMedium,
              fontSize: 8.5.sp,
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
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.appColors;

    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: colors.heroInnerSurface,
          borderRadius: BorderRadius.circular(13.r),
          border: Border.all(color: colors.heroInnerBorder),
        ),
        child: Row(
          children: [
            Text(
              value,
              style: TextStyle(
                color: colorScheme.onSurface,
                fontFamily: MyString.poppinsBold,
                fontSize: 15.sp,
              ),
            ),
            SizedBox(width: 7.w),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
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
