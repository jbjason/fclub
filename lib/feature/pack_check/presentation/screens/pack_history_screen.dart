import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/widgets/app_adaptive_dialog.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/core/widgets/feature_ambient_background.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../provider/pack_check_provider.dart';
import '../widgets/history/pack_history_hero.dart';
import '../widgets/history/pack_new_session_sheet.dart';
import '../widgets/history/pack_resume_session_card.dart';
import '../widgets/history/pack_session_detail_sheet.dart';
import '../widgets/pack_history_view.dart';
import 'pack_session_screen.dart';

class PackHistoryScreen extends StatelessWidget {
  const PackHistoryScreen({super.key});

  static Future<void> goToSession(
    BuildContext context,
    PackCheckProvider provider,
  ) => Navigator.push<void>(
    context,
    CupertinoPageRoute<void>(
      builder: (_) => ChangeNotifierProvider.value(
        value: provider,
        child: const PackSessionScreen(),
      ),
    ),
  );

  Future<void> _createSession(
    BuildContext context,
    PackCheckProvider provider,
  ) async {
    if (!provider.canCreateNew) return;
    final name = await PackNewSessionSheet.show(context);
    if (name == null || !context.mounted) return;
    provider.startDraft(name);
    await goToSession(context, provider);
  }

  Future<void> _deleteSession(
    BuildContext context,
    PackCheckProvider provider,
    String id,
  ) async {
    final confirmed = await AppAdaptiveDialog.confirm(
      context,
      title: 'pack_delete_session'.tr(),
      message: 'pack_delete_session_warning'.tr(),
      cancelLabel: 'cancel'.tr(),
      confirmLabel: 'delete'.tr(),
      destructive: true,
    );
    if (confirmed == true) await provider.deleteSession(id);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final themeColors = context.appColors;
    final headerAccent = themeColors.isDark
        ? themeColors.secondary
        : themeColors.primary;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorScheme.surface.withValues(alpha: 0.90),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'carry_check'.tr(),
              style: TextStyle(
                fontFamily: MyString.poppinsBold,
                fontSize: 15.5.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'pack_feature_subtitle'.tr().toUpperCase(),
              style: TextStyle(
                color: headerAccent,
                fontFamily: MyString.rubikMedium,
                fontSize: 7.2.sp,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: colorScheme.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 12.w),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
              decoration: BoxDecoration(
                color: headerAccent.withValues(
                  alpha: themeColors.isDark ? 0.16 : 0.10,
                ),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: headerAccent.withValues(alpha: 0.24)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    size: 13.r,
                    color: headerAccent,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'history'.tr(),
                    style: TextStyle(
                      color: headerAccent,
                      fontFamily: MyString.rubikMedium,
                      fontSize: 9.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: FeatureAmbientBackground(
          accent: themeColors.primary,
          secondaryAccent: themeColors.secondary,
          child: Consumer<PackCheckProvider>(
            builder: (context, provider, child) => PackHistoryView(
              header: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PackHistoryHero(
                    activeSession: provider.activeSession,
                    completedCount: provider.history.length,
                  ),
                  if (provider.hasActiveSession) ...[
                    SizedBox(height: 10.h),
                    PackResumeSessionCard(
                      session: provider.activeSession!,
                      isDraft: provider.isDraftMode,
                      onTap: () => goToSession(context, provider),
                    ),
                  ],
                ],
              ),
              onCreateNew: provider.canCreateNew
                  ? () => _createSession(context, provider)
                  : null,
              onView: (session) =>
                  PackSessionDetailSheet.show(context, session),
              onDelete: (id) => _deleteSession(context, provider, id),
            ),
          ),
        ),
      ),
    );
  }
}
