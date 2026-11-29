import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/core/util/currency_formatter.dart';
import 'package:fclub/feature/club/data/model/club_month_summary.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ClubDashboardHero extends StatelessWidget {
  const ClubDashboardHero({
    super.key,
    required this.summary,
    required this.isAdmin,
  });

  final ClubMonthSummary summary;
  final bool isAdmin;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final progressPercent = (summary.progress * 100).round();
    final radius = BorderRadius.circular(24.r);
    final secondaryAccent = colors.isDark
        ? colors.secondary
        : MyColor.onSecondaryFixedVariant;

    return Container(
      margin: EdgeInsets.fromLTRB(12.w, 6.h, 12.w, 8.h),
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: colors.isDark ? .18 : .10),
            blurRadius: 20,
            spreadRadius: -8,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: colors.heroGradient),
              ),
            ),
            Positioned(
              right: -36.r,
              top: -46.r,
              child: _HeroOrb(size: 160.r, color: colors.heroOrbSecondary),
            ),
            Positioned(
              left: -50.r,
              bottom: -70.r,
              child: _HeroOrb(size: 165.r, color: colors.heroOrbPrimary),
            ),
            Positioned(
              right: 16.w,
              top: 42.h,
              child: Transform.rotate(
                angle: -.12,
                child: Icon(
                  Icons.savings_rounded,
                  color: colors.primary.withValues(
                    alpha: colors.isDark ? .12 : .08,
                  ),
                  size: 76.r,
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(color: colors.heroBorder),
              ),
              padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 14.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _FrostedPill(
                        icon: CupertinoIcons.calendar,
                        label: DateFormat(
                          'MMMM yyyy',
                          context.locale.toString(),
                        ).format(summary.month).toUpperCase(),
                      ),
                      const Spacer(),
                      _FrostedPill(
                        icon: isAdmin
                            ? CupertinoIcons.checkmark_shield_fill
                            : CupertinoIcons.person_2_fill,
                        label: (isAdmin
                                ? 'club_admin_view'
                                : 'club_member_view')
                            .tr(),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'club_total_collected'.tr(),
                              style: TextStyle(
                                color: colorScheme.onSurfaceVariant,
                                fontFamily: MyString.rubikMedium,
                                fontSize: 8.sp,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2,
                              ),
                            ),
                            SizedBox(height: 1.h),
                            Text(
                              CurrencyFormatter.format(summary.collected),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: colorScheme.onSurface,
                                fontFamily: MyString.poppinsBold,
                                fontSize: 25.sp,
                                fontWeight: FontWeight.w800,
                                height: 1.15,
                                letterSpacing: -.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 9.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: colors.secondary.withValues(alpha: .14),
                          borderRadius: BorderRadius.circular(14.r),
                          border: Border.all(
                            color: colors.secondary.withValues(alpha: .32),
                          ),
                        ),
                        child: Text(
                          'club_funded_percent'.tr(
                            namedArgs: {'percent': '$progressPercent'},
                          ),
                          style: TextStyle(
                            color: secondaryAccent,
                            fontFamily: MyString.poppinsBold,
                            fontSize: 9.sp,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 3.h),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'club_collective_target'.tr(
                            namedArgs: {
                              'amount': CurrencyFormatter.format(summary.target),
                            },
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colorScheme.onSurfaceVariant,
                            fontFamily: MyString.rubikRegular,
                            fontSize: 9.5.sp,
                          ),
                        ),
                      ),
                      Text(
                        'club_members_count'.tr(
                          namedArgs: {'count': '${summary.memberCount}'},
                        ),
                        style: TextStyle(
                          color: colorScheme.onSurfaceVariant,
                          fontFamily: MyString.rubikRegular,
                          fontSize: 8.5.sp,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 9.h),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20.r),
                    child: LinearProgressIndicator(
                      value: summary.progress,
                      minHeight: 5.5.h,
                      backgroundColor: colors.heroTrackBackground,
                      valueColor: AlwaysStoppedAnimation(colors.primary),
                    ),
                  ),
                  SizedBox(height: 11.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: colors.heroInnerSurface,
                      borderRadius: BorderRadius.circular(15.r),
                      border: Border.all(color: colors.heroInnerBorder),
                    ),
                    child: Row(
                      children: [
                        _HeroMetric(
                          icon: CupertinoIcons.clock_fill,
                          label: 'club_outstanding'.tr(),
                          value: CurrencyFormatter.format(summary.outstanding),
                          color: colors.danger,
                        ),
                        _divider(colors.heroInnerBorder),
                        _HeroMetric(
                          icon: CupertinoIcons.hourglass,
                          label: 'club_pending_review'.tr(),
                          value: CurrencyFormatter.format(summary.pending),
                          color: colors.warning,
                        ),
                        _divider(colors.heroInnerBorder),
                        _HeroMetric(
                          icon: CupertinoIcons.person_2_fill,
                          label: 'club_members'.tr(),
                          value: '${summary.memberCount}',
                          color: secondaryAccent,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider(Color color) => Container(
    height: 26.h,
    width: 1,
    margin: EdgeInsets.symmetric(horizontal: 6.w),
    color: color,
  );
}

class _FrostedPill extends StatelessWidget {
  const _FrostedPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.appColors;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: colors.heroPillBackground,
        borderRadius: BorderRadius.circular(30.r),
        border: Border.all(color: colors.heroPillBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: colorScheme.primary, size: 11.r),
          SizedBox(width: 5.w),
          Text(
            label,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontFamily: MyString.poppinsMedium,
              fontSize: 8.5.sp,
              fontWeight: FontWeight.w600,
              letterSpacing: .5,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroOrb extends StatelessWidget {
  const _HeroOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Expanded(
      child: Row(
        children: [
          Container(
            width: 24.r,
            height: 24.r,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(icon, color: color, size: 12.r),
          ),
          SizedBox(width: 5.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontFamily: MyString.poppinsBold,
                    fontSize: 9.5.sp,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontFamily: MyString.rubikRegular,
                    fontSize: 7.5.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
