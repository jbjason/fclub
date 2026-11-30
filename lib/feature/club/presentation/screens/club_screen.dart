import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/core/widgets/feature_ambient_background.dart';
import 'package:fclub/core/widgets/app_nav_add_button.dart';
import 'package:fclub/core/navigation/app_adaptive_route.dart';
import 'package:fclub/feature/club/presentation/provider/club_provider.dart';
import 'package:fclub/feature/club/presentation/screens/club_details/club_add_entry_screen.dart';
import 'package:fclub/feature/club/presentation/widgets/club_widgets/club_dashboard_hero.dart';
import 'package:fclub/feature/club/presentation/widgets/club_widgets/club_overview_tab.dart';
import 'package:fclub/feature/club/presentation/widgets/club_widgets/club_payment_history_tab.dart';
import 'package:fclub/feature/club/presentation/widgets/club_widgets/club_segmented_tab_bar.dart';
import 'package:fclub/feature/club/presentation/widgets/member_management/club_member_management_sheet.dart';
import 'package:fclub/feature/club/presentation/widgets/project_setup/club_project_setup_panel.dart';
import 'package:fclub/feature/club/presentation/widgets/shared/club_state_panel.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class ClubScreen extends StatefulWidget {
  const ClubScreen({super.key});

  @override
  State<ClubScreen> createState() => _ClubScreenState();
}

class _ClubScreenState extends State<ClubScreen>
    with SingleTickerProviderStateMixin {
  bool get _isApple =>
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  void _openAddEntry() => Navigator.push<void>(
    context,
    appAdaptiveRoute<void>(builder: (_) => const ClubAddEntryScreen()),
  );
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ClubProvider>().initialize();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClubProvider>();
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        toolbarHeight: 52.h.clamp(48.0, 58.0),
        backgroundColor: colors.surface.withValues(alpha: .94),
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
              'club_page_kicker'.tr(),
              style: TextStyle(
                color: MyColor.primary,
                fontFamily: MyString.rubikMedium,
                fontSize: 8.sp,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.4,
              ),
            ),
          ],
        ),
        actions: [
          if (_isApple &&
              provider.loadError == null &&
              provider.currentMember != null)
            AppNavAddButton(
              label: 'club_add_entry'.tr(),
              onPressed: _openAddEntry,
            ),
          if (provider.canManageParticipants && provider.project != null)
            Padding(
              padding: EdgeInsets.only(right: 10.w),
              child: CupertinoButton(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                minimumSize: Size(36.r, 36.r),
                color: MyColor.primary.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(12.r),
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => const ClubMemberManagementSheet(),
                ),
                child: Icon(
                  CupertinoIcons.person_badge_plus_fill,
                  size: 18.r,
                  color: MyColor.primary,
                  semanticLabel: 'club_manage_members'.tr(),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: FeatureAmbientBackground(
          accent: MyColor.primary,
          secondaryAccent: MyColor.secondary,
          child: provider.isLoading && provider.payments.isEmpty
              ? const Center(child: CupertinoActivityIndicator())
              : provider.loadError != null
              ? ClubStatePanel(
                  icon: Icons.cloud_off_rounded,
                  title: 'club_load_error_title'.tr(),
                  message: provider.loadError!,
                  actionLabel: 'group_retry'.tr(),
                  onAction: () => provider.initialize(force: true),
                )
              : provider.project == null
              ? const ClubProjectSetupPanel()
              : !provider.canAccessProject
              ? ClubStatePanel(
                  icon: Icons.lock_outline_rounded,
                  title: 'project_access_required'.tr(),
                  message: 'club_access_required_message'.tr(),
                )
              : NestedScrollView(
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  headerSliverBuilder: (context, _) => [
                    SliverToBoxAdapter(
                      child: ClubDashboardHero(
                        summary: provider.currentMonthSummary,
                        isAdmin: provider.isAdmin,
                      ),
                    ),
                    SliverOverlapAbsorber(
                      handle: NestedScrollView.sliverOverlapAbsorberHandleFor(
                        context,
                      ),
                      sliver: SliverPersistentHeader(
                        pinned: true,
                        delegate: ClubSegmentedTabHeaderDelegate(
                          controller: _tabController,
                        ),
                      ),
                    ),
                  ],
                  body: TabBarView(
                    controller: _tabController,
                    children: [
                      ClubOverviewTab(summaries: provider.monthSummaries),
                      const ClubPaymentHistoryTab(),
                    ],
                  ),
                ),
        ),
      ),
      floatingActionButton:
          !_isApple &&
              provider.loadError == null &&
              provider.currentMember != null
          ? FloatingActionButton.extended(
              onPressed: _openAddEntry,
              shape: const StadiumBorder(),
              icon: Icon(CupertinoIcons.add_circled_solid, size: 19.r),
              label: Text(
                'club_add_entry'.tr(),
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
}
