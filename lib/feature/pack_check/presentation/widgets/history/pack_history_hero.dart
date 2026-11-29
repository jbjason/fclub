import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/feature/pack_check/data/model/pack_session.dart';
import 'package:flutter/material.dart';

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
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.appColors;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: colors.heroDecoration(borderRadius: BorderRadius.circular(30)),
      child: Stack(
        children: [
          Positioned(
            right: -28,
            top: -32,
            child: Icon(
              Icons.backpack_rounded,
              color: colors.primary.withValues(alpha: colors.isDark ? .12 : .07),
              size: 150,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: colors.heroPillBackground,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: colors.heroPillBorder),
                    ),
                    child: Icon(
                      Icons.luggage_rounded,
                      color: colorScheme.primary,
                      size: 28,
                    ),
                  ),
                  const Spacer(),
                  _HeroPill(
                    icon: activeSession == null
                        ? Icons.auto_awesome_rounded
                        : Icons.bolt_rounded,
                    text: activeSession == null
                        ? 'history'.tr()
                        : 'pack_active_status'.tr(),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'pack_feature_subtitle'.tr().toUpperCase(),
                style: TextStyle(
                  color: colorScheme.primary,
                  fontFamily: MyString.rubikMedium,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'pack_feature_title'.tr(),
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontFamily: MyString.poppinsBold,
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  _HeroStat(
                    value: activeSession == null ? '0' : '1',
                    label: 'pack_active_status'.tr(),
                  ),
                  const SizedBox(width: 10),
                  _HeroStat(value: '$completedCount', label: 'history'.tr()),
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: colors.heroPillBackground,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: colors.heroPillBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: colorScheme.primary),
          const SizedBox(width: 5),
          Text(
            text,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontFamily: MyString.rubikMedium,
              fontSize: 9,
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
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
        decoration: BoxDecoration(
          color: colors.heroInnerSurface,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: colors.heroInnerBorder),
        ),
        child: Row(
          children: [
            Text(
              value,
              style: TextStyle(
                color: colorScheme.onSurface,
                fontFamily: MyString.poppinsBold,
                fontSize: 20,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontFamily: MyString.rubikRegular,
                  fontSize: 10,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
