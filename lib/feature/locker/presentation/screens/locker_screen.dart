import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/core/widgets/feature_ambient_background.dart';
import 'package:fclub/feature/locker/data/models/locker_transaction.dart';
import 'package:fclub/feature/locker/presentation/provider/locker_provider.dart';
import 'package:fclub/feature/locker/presentation/screens/locker_add_transaction_screen.dart';
import 'package:fclub/feature/locker/presentation/widgets/overview/locker_balance_card.dart';
import 'package:fclub/feature/locker/presentation/widgets/overview/locker_transaction_list.dart';
import 'package:fclub/feature/locker/presentation/widgets/participants/locker_participant_management_sheet.dart';
import 'package:fclub/feature/locker/presentation/widgets/project_setup/locker_project_setup_panel.dart';
import 'package:fclub/feature/locker/presentation/widgets/shared/locker_state_panel.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class LockerScreen extends StatefulWidget {
  const LockerScreen({super.key});

  @override
  State<LockerScreen> createState() => _LockerScreenState();
}

class _LockerScreenState extends State<LockerScreen> {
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

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorScheme.surface.withValues(alpha: .92),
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
                color: MyColor.secondary,
                fontFamily: MyString.rubikMedium,
                fontSize: 8.sp,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.4,
              ),
            ),
          ],
        ),
        actions: [
          if (provider.canManageParticipants && provider.project != null)
            Padding(
              padding: EdgeInsets.only(right: 12.w),
              child: Semantics(
                button: true,
                label: 'locker_manage_participants'.tr(),
                child: Tooltip(
                  message: 'locker_manage_participants'.tr(),
                  child: CupertinoButton(
                    padding: EdgeInsets.all(8.r),
                    minimumSize: Size(36.r, 36.r),
                    color: MyColor.secondary.withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(12.r),
                    onPressed: () => showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      useSafeArea: true,
                      backgroundColor: Colors.transparent,
                      barrierColor: Colors.black.withValues(alpha: .58),
                      builder: (_) => const LockerParticipantManagementSheet(),
                    ),
                    child: Icon(
                      Icons.group_add_rounded,
                      size: 18.r,
                      color: MyColor.secondary,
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
          accent: MyColor.secondary,
          secondaryAccent: MyColor.primary,
          child: _body(provider),
        ),
      ),
      floatingActionButton:
          provider.project != null && provider.canAccessProject
          ? FloatingActionButton.extended(
              shape: const StadiumBorder(),
              backgroundColor: MyColor.secondary,
              foregroundColor: MyColor.onSecondary,
              onPressed: () => Navigator.push<void>(
                context,
                CupertinoPageRoute(
                  builder: (_) => const LockerAddTransactionScreen(),
                ),
              ),
              icon: Icon(Icons.add_rounded, size: 18.r),
              label: Text(
                'locker_add_transaction'.tr(),
                style: TextStyle(
                  fontFamily: MyString.poppinsMedium,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          : null,
    );
  }

  Widget _body(LockerProvider provider) {
    if (provider.isLoading) {
      return Center(child: CupertinoActivityIndicator(radius: 13.r));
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
          (transaction) => transaction.status == LockerTransactionStatus.pending,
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
          SizedBox(height: 8.h),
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
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: 3.w,
          height: 18.h,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [MyColor.secondary, MyColor.primary],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(4.r),
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            'locker_recent_activity'.tr(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colors.onSurface,
              fontFamily: MyString.poppinsBold,
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (pendingCount > 0)
          Container(
            margin: EdgeInsets.only(right: 7.w),
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
            decoration: BoxDecoration(
              color: MyColor.warning.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              'locker_pending_count'.tr(
                namedArgs: {'count': pendingCount.toString()},
              ),
              style: TextStyle(
                color: MyColor.warning,
                fontFamily: MyString.rubikMedium,
                fontSize: 8.5.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        Text(
          'locker_total_count'.tr(namedArgs: {'count': count.toString()}),
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontFamily: MyString.rubikRegular,
            fontSize: 9.5.sp,
          ),
        ),
      ],
    );
  }
}
