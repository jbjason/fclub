import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/feature/pack_check/data/model/pack_session.dart';
import 'package:fclub/feature/pack_check/presentation/widgets/shared/pack_gradient_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PackSessionHero extends StatelessWidget {
  const PackSessionHero({
    super.key,
    required this.session,
    required this.isCheckMode,
    required this.isDraft,
    required this.onPackTap,
  });

  final PackSession session;
  final bool isCheckMode;
  final bool isDraft;
  final VoidCallback onPackTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final current = isCheckMode
        ? session.checkedBackCount
        : session.packedCount;
    final total = isCheckMode ? session.packedCount : session.items.length;
    final progress = total == 0 ? 0.0 : current / total;

    return PackGradientBanner(
      gradient: isCheckMode
          ? PackGradientBanner.verifyHeroGradient(colors)
          : PackGradientBanner.defaultHeroGradient(colors),
      padding: EdgeInsets.all(13.w),
      borderRadius: 20.r,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 36.r,
                height: 36.r,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(11.r),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.22),
                  ),
                ),
                child: Icon(
                  isCheckMode
                      ? Icons.playlist_add_check_circle_rounded
                      : Icons.luggage_rounded,
                  color: Colors.white,
                  size: 19.r,
                ),
              ),
              SizedBox(width: 8.w),
              Flexible(child: _StatusPill(isDraft: isDraft)),
            ],
          ),
          SizedBox(height: 10.h),
          Text(
            session.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white,
              fontFamily: MyString.poppinsBold,
              fontSize: 17.5.sp,
              fontWeight: FontWeight.w800,
              height: 1.12,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            isCheckMode
                ? 'pack_count_verified'.tr(
                    namedArgs: {
                      'checked': '${session.checkedBackCount}',
                      'packed': '${session.packedCount}',
                    },
                  )
                : 'pack_count_selected'.tr(
                    namedArgs: {
                      'packed': '${session.packedCount}',
                      'total': '${session.items.length}',
                    },
                  ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.78),
              fontFamily: MyString.rubikRegular,
              fontSize: 9.5.sp,
            ),
          ),
          SizedBox(height: 10.h),
          _StepRail(isCheckMode: isCheckMode, onPackTap: onPackTap),
          SizedBox(height: 9.h),
          Row(
            children: [
              Expanded(
                child: _HeroProgressTrack(
                  progress: progress,
                  isCheckMode: isCheckMode,
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                '${(progress * 100).round()}%',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: MyString.poppinsBold,
                  fontSize: 10.5.sp,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroProgressTrack extends StatelessWidget {
  const _HeroProgressTrack({
    required this.progress,
    required this.isCheckMode,
  });

  final double progress;
  final bool isCheckMode;

  @override
  Widget build(BuildContext context) {
    final gradient = LinearGradient(
      colors: isCheckMode
          ? const [Color(0xFF34D399), Color(0xFF67E8F9)]
          : const [Color(0xFFE5C46F), Color(0xFF34D399)],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final fillWidth = progress <= 0
            ? 0.0
            : (constraints.maxWidth * progress).clamp(
                6.0,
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

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.isDraft});

  final bool isDraft;

  @override
  Widget build(BuildContext context) {
    final dotColor = isDraft
        ? const Color(0xFFFBBF24)
        : const Color(0xFF34D399);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.5.w, vertical: 3.5.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5.5.r,
            height: 5.5.r,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          SizedBox(width: 5.w),
          Flexible(
            child: Text(
              isDraft ? 'pack_draft'.tr() : 'pack_active_status'.tr(),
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

class _StepRail extends StatelessWidget {
  const _StepRail({required this.isCheckMode, required this.onPackTap});

  final bool isCheckMode;
  final VoidCallback onPackTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _Step(
            number: '1',
            label: 'pack_step_pack'.tr(),
            selected: !isCheckMode,
            complete: isCheckMode,
            onTap: onPackTap,
          ),
        ),
        Container(
          width: 16.w,
          height: 1.5,
          color: Colors.white.withValues(alpha: isCheckMode ? 0.55 : 0.25),
        ),
        Expanded(
          child: _Step(
            number: '2',
            label: 'pack_step_check'.tr(),
            selected: isCheckMode,
          ),
        ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.number,
    required this.label,
    required this.selected,
    this.complete = false,
    this.onTap,
  });

  final String number;
  final String label;
  final bool selected;
  final bool complete;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final active = selected || complete;
    final badgeColor = complete
        ? const Color(0xFF34D399)
        : selected
        ? const Color(0xFFE5C46F)
        : Colors.white.withValues(alpha: 0.28);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: active
              ? Colors.white.withValues(alpha: 0.16)
              : Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(11.r),
          border: Border.all(
            color: active
                ? Colors.white.withValues(alpha: 0.34)
                : Colors.white.withValues(alpha: 0.14),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 18.r,
              height: 18.r,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: badgeColor,
                shape: BoxShape.circle,
              ),
              child: complete
                  ? Icon(
                      Icons.check_rounded,
                      color: const Color(0xFF090F20),
                      size: 11.r,
                    )
                  : Text(
                      number,
                      style: TextStyle(
                        color: selected
                            ? const Color(0xFF090F20)
                            : Colors.white,
                        fontFamily: MyString.poppinsBold,
                        fontSize: 9.sp,
                      ),
                    ),
            ),
            SizedBox(width: 5.w),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: active ? 1.0 : 0.72),
                  fontFamily: MyString.rubikMedium,
                  fontSize: 9.sp,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
