import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/core/widgets/feature_ambient_background.dart';
import 'package:fclub/core/widgets/app_adaptive_dialog.dart';
import 'package:fclub/core/widgets/app_nav_add_button.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../provider/pack_check_provider.dart';
import '../widgets/pack_add_item_dialog.dart';
import '../widgets/pack_items_grid.dart';
import '../widgets/session/pack_instruction_card.dart';
import '../widgets/session/pack_session_action_bar.dart';
import '../widgets/session/pack_session_hero.dart';
import '../widgets/session/pack_verify_list.dart';

class PackSessionScreen extends StatefulWidget {
  const PackSessionScreen({super.key});

  @override
  State<PackSessionScreen> createState() => _PackSessionScreenState();
}

class _PackSessionScreenState extends State<PackSessionScreen> {
  bool get _isApple =>
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;
  bool _allowPop = false;

  Future<void> _exitAfterStateUpdate() async {
    setState(() => _allowPop = true);
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) Navigator.pop(context);
  }

  Future<void> _handleBack(
    BuildContext context,
    PackCheckProvider provider,
  ) async {
    if (provider.isCheckMode) {
      provider.enterPackMode();
      return;
    }
    if (!provider.isDraftMode) {
      Navigator.pop(context);
      return;
    }

    final discard = await AppAdaptiveDialog.confirm(
      context,
      title: 'pack_discard_title'.tr(),
      message: 'pack_discard_body'.tr(),
      cancelLabel: 'pack_keep_editing'.tr(),
      confirmLabel: 'pack_discard'.tr(),
      destructive: true,
    );
    if (discard == true && context.mounted) {
      provider.discardDraft();
      await _exitAfterStateUpdate();
    }
  }

  Future<void> _complete(
    BuildContext context,
    PackCheckProvider provider,
  ) async {
    final confirmed = await AppAdaptiveDialog.confirm(
      context,
      title: 'pack_all_clear'.tr(),
      message: 'pack_all_clear_body'.tr(),
      cancelLabel: 'cancel'.tr(),
      confirmLabel: 'pack_complete'.tr(),
    );
    if (confirmed != true) return;
    await provider.completeSession();
    if (context.mounted) await _exitAfterStateUpdate();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final themeColors = context.appColors;

    return Consumer<PackCheckProvider>(
      builder: (context, provider, child) {
        final session = provider.activeSession;
        final accent = provider.isCheckMode
            ? themeColors.secondary
            : themeColors.primary;

        final header = session == null
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PackSessionHero(
                    session: session,
                    isCheckMode: provider.isCheckMode,
                    isDraft: provider.isDraftMode,
                    onPackTap: provider.enterPackMode,
                  ),
                  SizedBox(height: 8.h),
                  PackInstructionCard(isCheckMode: provider.isCheckMode),
                ],
              );

        return PopScope(
          canPop: _allowPop || (!provider.isDraftMode && !provider.isCheckMode),
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) _handleBack(context, provider);
          },
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: colorScheme.surface.withValues(alpha: 0.90),
              leading: IconButton(
                onPressed: () => _handleBack(context, provider),
                icon: Icon(
                  provider.isCheckMode
                      ? CupertinoIcons.back
                      : provider.isDraftMode
                      ? Icons.close_rounded
                      : CupertinoIcons.back,
                ),
              ),
              title: Text(
                provider.isCheckMode
                    ? 'pack_verify_return'.tr()
                    : 'pack_select_items'.tr(),
                style: TextStyle(
                  fontFamily: MyString.poppinsBold,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              actions: [
                if (_isApple && session != null && !provider.isCheckMode)
                  AppNavAddButton(
                    label: 'pack_add_custom_item'.tr(),
                    onPressed: () => PackAddItemDialog.show(context),
                  ),
              ],
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Divider(
                  height: 1,
                  color: colorScheme.outlineVariant.withValues(alpha: 0.45),
                ),
              ),
            ),
            body: SafeArea(
              bottom: false,
              child: FeatureAmbientBackground(
                accent: accent,
                secondaryAccent: provider.isCheckMode
                    ? themeColors.primary
                    : themeColors.secondary,
                child: session == null
                    ? Center(
                        child: Text(
                          'pack_no_active'.tr(),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: MyString.rubikRegular,
                            fontSize: 12.sp,
                          ),
                        ),
                      )
                    : Column(
                        children: [
                          Expanded(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 240),
                              child: provider.isCheckMode
                                  ? PackVerifyList(
                                      key: const ValueKey('verify'),
                                      provider: provider,
                                      header: header,
                                    )
                                  : PackItemsGrid(
                                      key: const ValueKey('pack'),
                                      header: header,
                                    ),
                            ),
                          ),
                          if (!provider.isCheckMode && provider.hasPackedItems)
                            PackSessionActionBar(
                              icon: provider.isDraftMode
                                  ? Icons.rocket_launch_rounded
                                  : Icons.fact_check_rounded,
                              label: provider.isDraftMode
                                  ? 'pack_confirm_start'.tr()
                                  : 'pack_back_step2'.tr(),
                              subtitle: provider.isDraftMode
                                  ? 'pack_items_selected_sublabel'.tr(
                                      namedArgs: {
                                        'count': '${session.packedCount}',
                                      },
                                    )
                                  : 'pack_items_to_verify_count'.tr(
                                      namedArgs: {
                                        'count': '${session.packedCount}',
                                      },
                                    ),
                              onTap: provider.isDraftMode
                                  ? provider.confirmDraft
                                  : provider.enterCheckMode,
                            ),
                          if (provider.isCheckMode && session.allCheckedBack)
                            PackSessionActionBar(
                              icon: Icons.verified_rounded,
                              label: 'pack_all_here'.tr(),
                              subtitle: 'pack_session_move_to_history'.tr(),
                              completed: true,
                              onTap: () => _complete(context, provider),
                            ),
                        ],
                      ),
              ),
            ),
            floatingActionButton:
                !_isApple && session != null && !provider.isCheckMode
                ? SizedBox(
                    width: 48.r,
                    height: 48.r,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: themeColors.actionGradient,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: themeColors.primary.withValues(alpha: 0.28),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: FloatingActionButton(
                        heroTag: 'pack-add-item',
                        onPressed: () => PackAddItemDialog.show(context),
                        backgroundColor: Colors.transparent,
                        elevation: 0,
                        child: Icon(
                          Icons.add_rounded,
                          color: Colors.white,
                          size: 22.r,
                        ),
                      ),
                    ),
                  )
                : null,
          ),
        );
      },
    );
  }
}
