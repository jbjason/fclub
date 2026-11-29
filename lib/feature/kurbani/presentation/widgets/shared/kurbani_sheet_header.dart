import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:flutter/material.dart';

class KurbaniSheetHeader extends StatelessWidget {
  const KurbaniSheetHeader({
    super.key,
    required this.kicker,
    required this.title,
    required this.icon,
    this.accent = MyColor.primary,
    this.onClose,
  });

  final String kicker;
  final String title;
  final IconData icon;
  final Color accent;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.appColors;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 12, 18),
      decoration: BoxDecoration(
        gradient: colors.heroGradient,
        border: Border(bottom: BorderSide(color: colors.heroBorder)),
      ),
      child: Column(
        children: [
          Container(
            width: 46,
            height: 4,
            decoration: BoxDecoration(
              color: colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: accent.withValues(alpha: .28)),
                ),
                child: Icon(icon, color: accent),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kicker,
                      style: TextStyle(
                        color: accent,
                        fontFamily: MyString.rubikMedium,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                    Text(
                      title,
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontFamily: MyString.poppinsBold,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onClose ?? () => Navigator.pop(context),
                icon: Icon(
                  Icons.close_rounded,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
