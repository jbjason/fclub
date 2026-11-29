import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/core/util/currency_formatter.dart';
import 'package:fclub/feature/kurbani/data/models/kurbani_event.dart';
import 'package:fclub/feature/kurbani/data/models/kurbani_summary.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/shared/kurbani_status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class KurbaniEventHero extends StatelessWidget {
  const KurbaniEventHero({
    super.key,
    required this.event,
    required this.summary,
    required this.participantCount,
  });

  final KurbaniEvent event;
  final KurbaniSummary summary;
  final int participantCount;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final balanceColor = summary.isDeficit ? colors.danger : colors.success;

    return Container(
      margin: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 8.h),
      padding: EdgeInsets.all(14.w),
      decoration: colors.heroDecoration(
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'kurbani_event_dashboard'.tr(),
                      style: TextStyle(
                        color: colorScheme.primary,
                        fontFamily: MyString.rubikMedium,
                        fontSize: 8.sp,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      event.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontFamily: MyString.poppinsBold,
                        fontSize: 18.5.sp,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              KurbaniStatusBadge(status: event.status),
            ],
          ),
          SizedBox(height: 11.h),
          Row(
            children: [
              Expanded(
                child: _HeroMetric(
                  label: 'kurbani_collected'.tr(),
                  value: CurrencyFormatter.format(summary.totalCollected),
                  color: colors.secondary,
                ),
              ),
              SizedBox(width: 7.w),
              Expanded(
                child: _HeroMetric(
                  label: 'spent'.tr(),
                  value: CurrencyFormatter.format(summary.totalSpent),
                  color: colors.warning,
                ),
              ),
              SizedBox(width: 7.w),
              Expanded(
                child: _HeroMetric(
                  label: summary.isDeficit ? 'deficit'.tr() : 'surplus'.tr(),
                  value: CurrencyFormatter.format(summary.balance.abs()),
                  color: balanceColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(20.r),
            child: LinearProgressIndicator(
              value: summary.collectionProgress,
              minHeight: 5.h,
              backgroundColor: colors.heroTrackBackground,
              valueColor: AlwaysStoppedAnimation(colors.primary),
            ),
          ),
          SizedBox(height: 6.h),
          Row(
            children: [
              Expanded(
                child: Text(
                  'kurbani_collection_progress'.tr(
                    namedArgs: {
                      'percent':
                          '${(summary.collectionProgress * 100).round()}',
                    },
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontFamily: MyString.rubikRegular,
                    fontSize: 8.5.sp,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                'kurbani_participant_count'.tr(
                  namedArgs: {'count': '$participantCount'},
                ),
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontFamily: MyString.rubikRegular,
                  fontSize: 8.5.sp,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.appColors;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: colors.heroInnerSurface,
        borderRadius: BorderRadius.circular(13.r),
        border: Border.all(color: colors.heroInnerBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
          SizedBox(height: 2.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontFamily: MyString.poppinsBold,
                fontSize: 12.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
