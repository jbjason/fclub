import 'package:fclub/core/widgets/app_adaptive_refresh.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/widgets/app_adaptive_dialog.dart';
import 'package:fclub/core/util/my_dialog.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/core/services/auth/firebase_auth_service.dart';
import 'package:fclub/core/widgets/feature_ambient_background.dart';
import 'package:fclub/core/widgets/app_nav_add_button.dart';
import 'package:fclub/feature/home/presentation/provider/group_session_provider.dart';
import 'package:fclub/feature/kurbani/data/models/kurbani_event.dart';
import 'package:fclub/feature/kurbani/data/repositories/kurbani_repository.dart';
import 'package:fclub/feature/kurbani/presentation/provider/kurbani_event_provider.dart';
import 'package:fclub/feature/kurbani/presentation/provider/kurbani_provider.dart';
import 'package:fclub/feature/kurbani/presentation/screens/kurbani_details_screen.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/overview/kurbani_event_card.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/overview/kurbani_event_setup_sheet.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/overview/kurbani_overview_hero.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/overview/kurbani_project_setup_panel.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/shared/kurbani_pagination_footer.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/shared/kurbani_section_header.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/shared/kurbani_state_panel.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class KurbaniScreen extends StatefulWidget {
  const KurbaniScreen({super.key});

  @override
  State<KurbaniScreen> createState() => _KurbaniScreenState();
}

class _KurbaniScreenState extends State<KurbaniScreen> {
  bool get _isApple =>
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;
  static const int _historyPageSize = 10;
  int _visibleHistoryLimit = _historyPageSize;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<KurbaniProvider>().initialize();
    });
  }

  void _loadMoreHistory(int totalCount) {
    if (_visibleHistoryLimit >= totalCount) return;
    setState(() {
      _visibleHistoryLimit = (_visibleHistoryLimit + _historyPageSize).clamp(
        0,
        totalCount,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KurbaniProvider>();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(
          context,
        ).colorScheme.surface.withValues(alpha: .92),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              provider.project?.name ?? 'kurbani_feature_title'.tr(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              'kurbani_page_kicker'.tr(),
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
              provider.project != null &&
              provider.canManage &&
              provider.activeEvent == null)
            AppNavAddButton(
              label: 'kurbani_new_event'.tr(),
              onPressed: provider.isSubmitting ? null : _openEventSetup,
            ),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: FeatureAmbientBackground(
          accent: MyColor.primary,
          secondaryAccent: MyColor.secondary,
          child: _body(provider),
        ),
      ),
      floatingActionButton:
          !_isApple &&
              provider.project != null &&
              provider.canManage &&
              provider.activeEvent == null
          ? FloatingActionButton.extended(
              backgroundColor: MyColor.primary,
              foregroundColor: MyColor.onPrimary,
              shape: const StadiumBorder(),
              onPressed: provider.isSubmitting ? null : _openEventSetup,
              icon: Icon(CupertinoIcons.add_circled_solid, size: 19.r),
              label: Text(
                'kurbani_new_event'.tr(),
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

  Widget _body(KurbaniProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CupertinoActivityIndicator());
    }
    if (provider.loadError != null) {
      return KurbaniStatePanel(
        icon: Icons.cloud_off_rounded,
        title: 'kurbani_load_error_title'.tr(),
        message: provider.loadError!.tr(),
        actionLabel: 'group_retry'.tr(),
        onAction: () => provider.initialize(force: true),
      );
    }
    if (provider.project == null) return const KurbaniProjectSetupPanel();

    final active = provider.activeEvent;
    final completed = provider.completedEvents;
    final shownHistoryCount = completed.length.clamp(0, _visibleHistoryLimit);
    final pagedHistory = completed
        .take(shownHistoryCount)
        .toList(growable: false);

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification is ScrollUpdateNotification &&
            notification.metrics.pixels >=
                notification.metrics.maxScrollExtent - 160 &&
            shownHistoryCount < completed.length) {
          _loadMoreHistory(completed.length);
        }
        return false;
      },
      child: AppAdaptiveRefresh(
        onRefresh: () => provider.initialize(force: true),
        scrollView: CustomScrollView(
          key: const PageStorageKey<String>('kurbani-overview-scroll'),
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    KurbaniOverviewHero(
                      projectName: provider.projectName,
                      activeEvent: active,
                      completedCount: completed.length,
                    ),
                    SizedBox(height: 16.h),
                    KurbaniSectionHeader(
                      title: 'kurbani_current_event'.tr(),
                      subtitle: active == null
                          ? 'kurbani_no_current_event'.tr()
                          : 'kurbani_current_event_hint'.tr(),
                      icon: Icons.auto_awesome_rounded,
                      accent: MyColor.success,
                    ),
                    SizedBox(height: 9.h),
                    if (active == null)
                      KurbaniStatePanel(
                        compact: true,
                        icon: Icons.nightlight_outlined,
                        title: 'kurbani_ready_for_event'.tr(),
                        message: provider.canManage
                            ? 'kurbani_ready_admin_message'.tr()
                            : 'kurbani_ready_member_message'.tr(),
                      )
                    else
                      KurbaniEventCard(
                        event: active,
                        canManage: provider.canManage,
                        onOpen: () => _openManagement(active),
                        onComplete: () => _confirmComplete(active),
                        onDelete: () => _confirmDelete(active),
                      ),
                    SizedBox(height: 18.h),
                    KurbaniSectionHeader(
                      title: 'kurbani_event_history'.tr(),
                      subtitle: 'kurbani_history_count'.tr(
                        namedArgs: {'count': '${completed.length}'},
                      ),
                      icon: Icons.history_rounded,
                      accent: MyColor.primary,
                    ),
                    SizedBox(height: 9.h),
                  ],
                ),
              ),
            ),
            if (completed.isEmpty)
              SliverPadding(
                padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 96.h),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    'kurbani_no_history'.tr(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontFamily: MyString.rubikRegular,
                      fontSize: 11.sp,
                    ),
                  ),
                ),
              )
            else ...[
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                sliver: SliverList.builder(
                  itemCount: pagedHistory.length,
                  itemBuilder: (context, index) {
                    final event = pagedHistory[index];
                    return Padding(
                      padding: EdgeInsets.only(bottom: 8.h),
                      child: KurbaniEventCard(
                        event: event,
                        canManage: provider.canManage,
                        onOpen: () => _openManagement(event),
                        onDelete: () => _confirmDelete(event),
                      ),
                    );
                  },
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 96.h),
                sliver: SliverToBoxAdapter(
                  child: KurbaniPaginationFooter(
                    shownCount: shownHistoryCount,
                    totalCount: completed.length,
                    onLoadMore: () => _loadMoreHistory(completed.length),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _openEventSetup() async {
    final event = await showModalBottomSheet<KurbaniEvent>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: .6),
      builder: (_) => const KurbaniEventSetupSheet(),
    );
    if (event != null && mounted) _openManagement(event);
  }

  void _openManagement(KurbaniEvent event) {
    final repository = context.read<KurbaniRepository>();
    final groupSession = context.read<GroupSessionProvider>();
    final authService = context.read<FirebaseAuthService>();
    Navigator.push<void>(
      context,
      CupertinoPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => KurbaniEventProvider(
            repository: repository,
            groupSession: groupSession,
            authService: authService,
            event: event,
          ),
          child: const KurbaniDetailsScreen(),
        ),
      ),
    );
  }

  Future<void> _confirmComplete(KurbaniEvent event) async {
    final confirmed = await _confirm(
      title: 'kurbani_finish_title'.tr(),
      message: 'kurbani_finish_body'.tr(),
      confirmLabel: 'kurbani_finish'.tr(),
      destructive: false,
    );
    if (confirmed != true || !mounted) return;
    await _run(() => context.read<KurbaniProvider>().completeEvent(event.id));
  }

  Future<void> _confirmDelete(KurbaniEvent event) async {
    final confirmed = await _confirm(
      title: 'kurbani_delete_title'.tr(namedArgs: {'name': event.name}),
      message: 'kurbani_delete_body'.tr(),
      confirmLabel: 'delete'.tr(),
      destructive: true,
    );
    if (confirmed != true || !mounted) return;
    await _run(() => context.read<KurbaniProvider>().deleteEvent(event.id));
  }

  Future<bool?> _confirm({
    required String title,
    required String message,
    required String confirmLabel,
    required bool destructive,
  }) => AppAdaptiveDialog.confirm(
    context,
    title: title,
    message: message,
    cancelLabel: 'cancel'.tr(),
    confirmLabel: confirmLabel,
    destructive: destructive,
  );

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      if (!mounted) return;
      final key = context.read<KurbaniProvider>().actionError;
      MyDialog().showFailedToast(
        context: context,
        msg: (key ?? 'kurbani_error_unknown').tr(),
      );
    }
  }
}
