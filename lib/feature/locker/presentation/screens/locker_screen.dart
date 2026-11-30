import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/core/widgets/feature_ambient_background.dart';
import 'package:fclub/core/widgets/app_nav_add_button.dart';
import 'package:fclub/core/navigation/app_adaptive_route.dart';
import 'package:fclub/feature/locker/data/models/locker_transaction.dart';
import 'package:fclub/feature/locker/presentation/provider/locker_provider.dart';
import 'package:fclub/feature/locker/presentation/screens/locker_add_transaction_screen.dart';
import 'package:fclub/feature/locker/presentation/widgets/overview/locker_balance_card.dart';
import 'package:fclub/feature/locker/presentation/widgets/overview/locker_transaction_list.dart';
import 'package:fclub/feature/locker/presentation/widgets/participants/locker_participant_management_sheet.dart';
import 'package:fclub/feature/locker/presentation/widgets/project_setup/locker_project_setup_panel.dart';
import 'package:fclub/feature/locker/presentation/widgets/shared/locker_section_title.dart';
import 'package:fclub/feature/locker/presentation/widgets/shared/locker_state_panel.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class LockerScreen extends StatefulWidget {
  const LockerScreen({super.key});

  @override
  State<LockerScreen> createState() => _LockerScreenState();
}

class _LockerScreenState extends State<LockerScreen> {
  bool get _isApple =>
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  void _openAddTransaction() => Navigator.push<void>(
    context,
    appAdaptiveRoute<void>(builder: (_) => const LockerAddTransactionScreen()),
  );
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<LockerProvider>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LockerProvider>();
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
              provider.projectName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              'locker_page_kicker'.tr(),
              style: TextStyle(
                color: headerAccent,
                fontFamily: MyString.rubikMedium,
                fontSize: 7.5.sp,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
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
          if (_isApple && provider.project != null && provider.canAccessProject)
            AppNavAddButton(
              label: 'locker_add_transaction'.tr(),
              onPressed: _openAddTransaction,
            ),
          if (provider.canManageParticipants && provider.project != null)
            Padding(
              padding: EdgeInsets.only(right: 12.w),
              child: Semantics(
                button: true,
                label: 'locker_manage_participants'.tr(),
                child: Tooltip(
                  message: 'locker_manage_participants'.tr(),
                  child: CupertinoButton(
                    padding: EdgeInsets.all(7.r),
                    minimumSize: Size(34.r, 34.r),
                    color: headerAccent.withValues(
                      alpha: themeColors.isDark ? 0.16 : 0.10,
                    ),
                    borderRadius: BorderRadius.circular(11.r),
                    onPressed: () => showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      useSafeArea: true,
                      backgroundColor: Colors.transparent,
                      barrierColor: Colors.black.withValues(alpha: 0.56),
                      builder: (_) => const LockerParticipantManagementSheet(),
                    ),
                    child: Icon(
                      Icons.group_add_rounded,
                      size: 17.r,
                      color: headerAccent,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: FeatureAmbientBackground(
          accent: themeColors.secondary,
          secondaryAccent: themeColors.primary,
          child: _body(provider),
        ),
      ),
      floatingActionButton:
          !_isApple && provider.project != null && provider.canAccessProject
          ? Container(
              decoration: BoxDecoration(
                gradient: themeColors.actionGradient,
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(
                    color: themeColors.primary.withValues(
                      alpha: themeColors.isDark ? 0.34 : 0.22,
                    ),
                    blurRadius: 16,
                    offset: const Offset(0, 7),
                  ),
                ],
              ),
              child: FloatingActionButton.extended(
                elevation: 0,
                focusElevation: 0,
                hoverElevation: 0,
                highlightElevation: 0,
                shape: const StadiumBorder(),
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                onPressed: _openAddTransaction,
                icon: Icon(Icons.add_rounded, size: 17.r),
                label: Text(
                  'locker_add_transaction'.tr(),
                  style: TextStyle(
                    fontFamily: MyString.poppinsMedium,
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            )
          : null,
    );
  }

  Widget _body(LockerProvider provider) {
    if (provider.isLoading) {
      return Center(child: CupertinoActivityIndicator(radius: 12.r));
    }
    if (provider.loadError != null) {
      return LockerStatePanel(
        icon: Icons.cloud_off_rounded,
        title: 'locker_load_error_title'.tr(),
        message: provider.loadError!,
        actionLabel: 'group_retry'.tr(),
        onAction: () => provider.initialize(force: true),
      );
    }
    if (provider.project == null) return const LockerProjectSetupPanel();
    if (!provider.canAccessProject) {
      return LockerStatePanel(
        icon: Icons.lock_outline_rounded,
        title: 'project_access_required'.tr(),
        message: 'locker_access_required_message'.tr(),
      );
    }

    final pendingCount = provider.transactions
        .where(
          (transaction) =>
              transaction.status == LockerTransactionStatus.pending,
        )
        .length;

    return LockerTransactionList(
      transactions: provider.transactions,
      participants: provider.participants,
      onRefresh: () => provider.initialize(force: true),
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LockerBalanceCard(
            currentCash: provider.currentCash,
            collected: provider.totalContributions,
            spent: provider.totalExpenses,
            participantCount: provider.participants.length,
            pendingCount: pendingCount,
            isAdmin: provider.isAdmin,
          ),
          SizedBox(height: 12.h),
          _ActivityHeader(
            count: provider.transactions.length,
            pendingCount: pendingCount,
          ),
          SizedBox(height: 6.h),
        ],
      ),
    );
  }
}

class _ActivityHeader extends StatelessWidget {
  const _ActivityHeader({required this.count, required this.pendingCount});

  final int count;
  final int pendingCount;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final themeColors = context.appColors;

    return LockerSectionTitle(
      title: 'locker_recent_activity'.tr(),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (pendingCount > 0)
            Container(
              margin: EdgeInsets.only(right: 5.w),
              padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
              decoration: BoxDecoration(
                color: themeColors.warning.withValues(
                  alpha: themeColors.isDark ? 0.16 : 0.11,
                ),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'locker_pending_count'.tr(
                  namedArgs: {'count': pendingCount.toString()},
                ),
                style: TextStyle(
                  color: themeColors.warning,
                  fontFamily: MyString.rubikMedium,
                  fontSize: 8.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(
                alpha: themeColors.isDark ? 0.16 : 0.08,
              ),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'locker_total_count'.tr(namedArgs: {'count': count.toString()}),
              style: TextStyle(
                color: themeColors.isDark
                    ? colorScheme.onSurfaceVariant
                    : colorScheme.primary,
                fontFamily: MyString.rubikMedium,
                fontSize: 8.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
