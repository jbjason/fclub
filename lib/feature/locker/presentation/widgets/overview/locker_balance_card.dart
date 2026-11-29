import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/core/util/currency_formatter.dart';
import 'package:fclub/feature/locker/presentation/widgets/shared/locker_gradient_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LockerBalanceCard extends StatelessWidget {
  const LockerBalanceCard({
    super.key,
    required this.currentCash,
    required this.collected,
    required this.spent,
    required this.participantCount,
    required this.pendingCount,
    required this.isAdmin,
  });

  final double currentCash;
  final double collected;
  final double spent;
  final int participantCount;
  final int pendingCount;
  final bool isAdmin;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isNegative = currentCash < 0;
    final progress = collected <= 0
        ? 0.0
        : (spent / collected).clamp(0, 1.0).toDouble();

    final healthColor = isNegative
        ? const Color(0xFFFB7185)
        : progress >= 0.8
        ? const Color(0xFFFBBF24)
        : const Color(0xFF34D399);
    final healthLabel =
        (isNegative
                ? 'locker_health_overdrawn'
                : progress >= 0.8
                ? 'locker_health_low'
                : 'locker_health_healthy')
            .tr();

    return LockerGradientBanner(
      gradient: isNegative
          ? const LinearGradient(
              colors: [Color(0xFF281022), Color(0xFF4C152B), Color(0xFF881337)],
              stops: [0.0, 0.55, 1.0],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            )
          : LockerGradientBanner.defaultHeroGradient(colors),
      padding: EdgeInsets.all(13.w),
      borderRadius: 20.r,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: _FrostedHeroPill(
                  leading: Container(
                    width: 6.r,
                    height: 6.r,
                    decoration: BoxDecoration(
                      color: healthColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: healthColor.withValues(alpha: 0.75),
                          blurRadius: 5,
                        ),
                      ],
                    ),
                  ),
                  label: healthLabel.toUpperCase(),
                ),
              ),
              SizedBox(width: 6.w),
              Flexible(
                child: _FrostedHeroPill(
                  leading: Icon(
                    isAdmin
                        ? Icons.verified_user_rounded
                        : Icons.shield_outlined,
                    color: colors.isDark
                        ? colors.secondary
                        : const Color(0xFFE5C46F),
                    size: 12.r,
                  ),
                  label: (isAdmin
                          ? 'locker_admin_vault'
                          : 'locker_member_vault')
                      .tr(),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Text(
            'locker_current_cash'.tr().toUpperCase(),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.72),
              fontFamily: MyString.rubikMedium,
              fontSize: 8.5.sp,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.1,
            ),
          ),
          SizedBox(height: 2.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              CurrencyFormatter.format(currentCash),
              style: TextStyle(
                color: isNegative ? const Color(0xFFFDA4AF) : Colors.white,
                fontFamily: MyString.poppinsBold,
                fontSize: 23.sp,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
                height: 1.08,
              ),
            ),
          ),
          if (isNegative) ...[
            SizedBox(height: 2.h),
            Text(
              'locker_exceeded'.tr(),
              style: TextStyle(
                color: const Color(0xFFFECDD3),
                fontFamily: MyString.rubikMedium,
                fontSize: 8.5.sp,
              ),
            ),
          ],
          SizedBox(height: 9.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'locker_used_percent'.tr(
                    namedArgs: {'percent': '${(progress * 100).round()}'},
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.84),
                    fontFamily: MyString.rubikMedium,
                    fontSize: 8.2.sp,
                  ),
                ),
              ),
              SizedBox(width: 6.w),
              Flexible(
                child: Text(
                  'locker_vault_summary'.tr(
                    namedArgs: {
                      'members': '$participantCount',
                      'pending': '$pendingCount',
                    },
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontFamily: MyString.rubikRegular,
                    fontSize: 8.2.sp,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 4.5.h),
          _HeroProgressBar(progress: progress, isNegative: isNegative),
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                child: _GlassMetricCard(
                  icon: Icons.south_west_rounded,
                  iconColor: const Color(0xFF34D399),
                  label: 'collected'.tr(),
                  amount: collected,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: _GlassMetricCard(
                  icon: Icons.north_east_rounded,
                  iconColor: const Color(0xFFFB7185),
                  label: 'spent'.tr(),
                  amount: spent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FrostedHeroPill extends StatelessWidget {
  const _FrostedHeroPill({required this.leading, required this.label});

  final Widget leading;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.5.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          leading,
          SizedBox(width: 4.w),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontFamily: MyString.rubikMedium,
                fontSize: 7.8.sp,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroProgressBar extends StatelessWidget {
  const _HeroProgressBar({required this.progress, required this.isNegative});

  final double progress;
  final bool isNegative;

  @override
  Widget build(BuildContext context) {
    final gradient = LinearGradient(
      colors: isNegative
          ? const [Color(0xFFFB7185), Color(0xFFFDA4AF)]
          : const [Color(0xFF34D399), Color(0xFFE5C46F)],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final fillWidth = progress <= 0
            ? 0.0
            : (constraints.maxWidth * progress).clamp(
                8.0,
                constraints.maxWidth,
              );
        return Container(
          height: 5.h,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(999),
          ),
          alignment: AlignmentDirectional.centerStart,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            width: fillWidth,
            height: 5.h,
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        );
      },
    );
  }
}

class _GlassMetricCard extends StatelessWidget {
  const _GlassMetricCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.amount,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final double amount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(13.r),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          Container(
            width: 26.r,
            height: 26.r,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.22),
              shape: BoxShape.circle,
              border: Border.all(color: iconColor.withValues(alpha: 0.45)),
            ),
            child: Icon(icon, size: 13.5.r, color: iconColor),
          ),
          SizedBox(width: 7.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  CurrencyFormatter.format(amount),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: MyString.poppinsBold,
                    fontSize: 10.5.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontFamily: MyString.rubikRegular,
                    fontSize: 8.sp,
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
