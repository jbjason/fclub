import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/feature/pack_check/data/model/pack_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../shared/pack_card_shell.dart';

class PackResumeSessionCard extends StatelessWidget {
  const PackResumeSessionCard({
    super.key,
    required this.session,
    required this.isDraft,
    required this.onTap,
  });

  final PackSession session;
  final bool isDraft;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final themeColors = context.appColors;
    final accent = isDraft ? themeColors.warning : themeColors.primary;

    return PackCardShell(
      accent: accent,
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      padding: EdgeInsets.all(11.w),
      child: Row(
        children: [
          Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [accent, accent.withValues(alpha: 0.68)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(13.r),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.20),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              isDraft ? Icons.edit_note_rounded : Icons.route_rounded,
              color: Colors.white,
              size: 20.r,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontFamily: MyString.poppinsBold,
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  isDraft
                      ? 'pack_draft_subtitle'.tr(
                          namedArgs: {'count': '${session.packedCount}'},
                        )
                      : 'pack_active_subtitle'.tr(
                          namedArgs: {
                            'packed': '${session.packedCount}',
                            'total': '${session.items.length}',
                          },
                        ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontFamily: MyString.rubikRegular,
                    fontSize: 9.5.sp,
                    height: 1.32,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 6.w),
          Container(
            width: 30.r,
            height: 30.r,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: themeColors.isDark ? 0.16 : 0.11),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.arrow_forward_rounded,
              color: accent,
              size: 16.r,
            ),
          ),
        ],
      ),
    );
  }
}
