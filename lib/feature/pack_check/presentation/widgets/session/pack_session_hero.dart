import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/feature/pack_check/data/model/pack_session.dart';
import 'package:flutter/material.dart';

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
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final current = isCheckMode
        ? session.checkedBackCount
        : session.packedCount;
    final total = isCheckMode ? session.packedCount : session.items.length;
    final progress = total == 0 ? 0.0 : current / total;
    final modeAccent = isCheckMode ? colors.secondary : colors.primary;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: colors.heroDecoration(borderRadius: BorderRadius.circular(29)),
      child: Stack(
        children: [
          Positioned(
            right: -25,
            top: -22,
            child: Icon(
              isCheckMode ? Icons.fact_check_rounded : Icons.backpack_rounded,
              size: 128,
              color: modeAccent.withValues(alpha: colors.isDark ? .12 : .07),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: colors.heroPillBackground,
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(color: colors.heroPillBorder),
                    ),
                    child: Icon(
                      isCheckMode
                          ? Icons.playlist_add_check_circle_rounded
                          : Icons.luggage_rounded,
                      color: modeAccent,
                    ),
                  ),
                  const Spacer(),
                  _StatusPill(isDraft: isDraft),
                ],
              ),
              const SizedBox(height: 15),
              Text(
                session.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontFamily: MyString.poppinsBold,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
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
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontFamily: MyString.rubikRegular,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 17),
              _StepRail(isCheckMode: isCheckMode, onPackTap: onPackTap),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: progress),
                        duration: const Duration(milliseconds: 420),
                        curve: Curves.easeOutCubic,
                        builder: (_, value, child) => LinearProgressIndicator(
                          value: value,
                          minHeight: 7,
                          backgroundColor: colors.heroTrackBackground,
                          valueColor: AlwaysStoppedAnimation(modeAccent),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${(progress * 100).round()}%',
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontFamily: MyString.poppinsBold,
                      fontSize: 12,
                    ),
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

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.isDraft});

  final bool isDraft;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final accent = isDraft ? colors.warning : colors.success;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: accent.withValues(alpha: .35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            isDraft ? 'pack_draft'.tr() : 'pack_active_status'.tr(),
            style: TextStyle(
              color: accent,
              fontFamily: MyString.rubikMedium,
              fontSize: 9,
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
    final colors = context.appColors;
    return Row(
      children: [
        Expanded(
          child: _Step(
            number: '1',
            label: 'pack_step_pack'.tr(),
            accent: colors.primary,
            selected: !isCheckMode,
            complete: isCheckMode,
            onTap: onPackTap,
          ),
        ),
        Container(
          width: 28,
          height: 2,
          color: isCheckMode ? colors.secondary : colors.heroInnerBorder,
        ),
        Expanded(
          child: _Step(
            number: '2',
            label: 'pack_step_check'.tr(),
            accent: colors.secondary,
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
    required this.accent,
    required this.selected,
    this.complete = false,
    this.onTap,
  });

  final String number;
  final String label;
  final Color accent;
  final bool selected;
  final bool complete;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.appColors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
        decoration: BoxDecoration(
          color: (selected || complete)
              ? accent.withValues(alpha: .14)
              : colors.heroInnerSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: (selected || complete)
                ? accent.withValues(alpha: .36)
                : colors.heroInnerBorder,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
              child: complete
                  ? Icon(
                      Icons.check_rounded,
                      color: colorScheme.onPrimary,
                      size: 14,
                    )
                  : Text(
                      number,
                      style: TextStyle(
                        color: colorScheme.onPrimary,
                        fontFamily: MyString.poppinsBold,
                        fontSize: 10,
                      ),
                    ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontFamily: MyString.rubikMedium,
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
