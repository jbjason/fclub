import 'package:fclub/core/widgets/app_adaptive_refresh.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/feature/club/data/model/club_member.dart';
import 'package:fclub/feature/club/data/model/club_month_payment_filter.dart';
import 'package:fclub/feature/club/data/model/club_payment.dart';
import 'package:fclub/feature/club/presentation/provider/club_month_payment_details_provider.dart';
import 'package:fclub/feature/club/presentation/provider/club_provider.dart';
import 'package:fclub/feature/club/presentation/screens/club_details/club_payment_details_screen.dart';
import 'package:fclub/feature/club/presentation/widgets/month_payment_details/club_month_payment_filter_bar.dart';
import 'package:fclub/feature/club/presentation/widgets/month_payment_details/club_month_payment_filter_sheet.dart';
import 'package:fclub/feature/club/presentation/widgets/month_payment_details/club_month_payment_hero.dart';
import 'package:fclub/feature/club/presentation/widgets/month_payment_details/club_month_payment_list.dart';
import 'package:fclub/feature/club/presentation/widgets/shared/club_pagination_footer.dart';
import 'package:fclub/feature/club/presentation/widgets/shared/club_payment_review_actions.dart';
import 'package:fclub/feature/club/presentation/widgets/shared/club_state_panel.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class ClubMonthPaymentDetailsView extends StatefulWidget {
  const ClubMonthPaymentDetailsView({super.key});

  @override
  State<ClubMonthPaymentDetailsView> createState() =>
      _ClubMonthPaymentDetailsViewState();
}

class _ClubMonthPaymentDetailsViewState
    extends State<ClubMonthPaymentDetailsView> {
  static const int _pageSize = 15;

  int _visibleLimit = _pageSize;

  void _loadMore(int totalCount) {
    if (_visibleLimit >= totalCount) return;
    setState(() {
      _visibleLimit = (_visibleLimit + _pageSize).clamp(0, totalCount);
    });
  }

  @override
  Widget build(BuildContext context) {
    final clubProvider = context.watch<ClubProvider>();
    final detailsProvider = context.watch<ClubMonthPaymentDetailsProvider>();
    final accessiblePayments = clubProvider.visiblePayments;
    final allPayments = detailsProvider.monthPayments(accessiblePayments);
    final visiblePayments = detailsProvider.filteredPayments(
      accessiblePayments,
    );
    final shownCount = visiblePayments.length.clamp(0, _visibleLimit);
    final paged = visiblePayments.take(shownCount).toList(growable: false);
    final summary = detailsProvider.summary(
      payments: accessiblePayments,
      memberCount: clubProvider.isAdmin ? clubProvider.members.length : 1,
      perMemberTarget: clubProvider.monthlyTargetPerMember,
    );
    final paymentUserIds = detailsProvider.paymentUserIds(accessiblePayments);
    final filterMembers = clubProvider.members
        .where((member) => paymentUserIds.contains(member.id))
        .toList(growable: false);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(title: Text('club_month_payments_title'.tr())),
      body: SafeArea(
        child: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification is ScrollUpdateNotification &&
                notification.metrics.pixels >=
                    notification.metrics.maxScrollExtent - 160 &&
                shownCount < visiblePayments.length) {
              _loadMore(visiblePayments.length);
            }
            return false;
          },
          child: AppAdaptiveRefresh(
            onRefresh: () => clubProvider.initialize(force: true),
            scrollView: CustomScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                SliverToBoxAdapter(
                  child: ClubMonthPaymentHero(
                    summary: summary,
                    paymentCount: allPayments.length,
                  ),
                ),
                SliverToBoxAdapter(
                  child: ClubMonthPaymentFilterBar(
                    filter: detailsProvider.filter,
                    shownCount: visiblePayments.length,
                    totalCount: allPayments.length,
                    onStatusChanged: (status) {
                      setState(() => _visibleLimit = _pageSize);
                      detailsProvider.selectStatus(status);
                    },
                    onClear: () {
                      setState(() => _visibleLimit = _pageSize);
                      detailsProvider.clearFilters();
                    },
                    onMoreFilters: () =>
                        _showFilters(context, detailsProvider, filterMembers),
                  ),
                ),
                if (clubProvider.isLoading && clubProvider.payments.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CupertinoActivityIndicator()),
                  )
                else if (clubProvider.loadError != null && allPayments.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: ClubStatePanel(
                      icon: Icons.cloud_off_rounded,
                      title: 'club_payment_load_error'.tr(),
                      message: clubProvider.loadError!,
                      actionLabel: 'group_retry'.tr(),
                      onAction: () => clubProvider.initialize(force: true),
                    ),
                  )
                else if (visiblePayments.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: ClubStatePanel(
                      icon: detailsProvider.filter.isEmpty
                          ? Icons.calendar_view_month_rounded
                          : Icons.filter_alt_off_rounded,
                      title: detailsProvider.filter.isEmpty
                          ? 'club_no_records_month'.tr()
                          : 'club_payment_no_filter_results'.tr(),
                      message: detailsProvider.filter.isEmpty
                          ? 'club_no_month_payments_message'.tr()
                          : 'club_payment_no_filter_results_message'.tr(),
                      actionLabel: detailsProvider.filter.isEmpty
                          ? null
                          : 'club_clear_filters'.tr(),
                      onAction: detailsProvider.filter.isEmpty
                          ? null
                          : () {
                              setState(() => _visibleLimit = _pageSize);
                              detailsProvider.clearFilters();
                            },
                    ),
                  )
                else ...[
                  ClubMonthPaymentList(
                    payments: paged,
                    isAdmin: clubProvider.isAdmin,
                    memberById: clubProvider.memberById,
                    onPaymentTap: (payment) =>
                        _openMemberPayments(context, clubProvider, payment),
                    onStatusChanged: (payment, status) =>
                        ClubPaymentReviewActions.updateStatus(
                          context,
                          payment,
                          status,
                        ),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 24.h),
                    sliver: SliverToBoxAdapter(
                      child: ClubPaginationFooter(
                        shownCount: paged.length,
                        totalCount: visiblePayments.length,
                        onLoadMore: () => _loadMore(visiblePayments.length),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showFilters(
    BuildContext context,
    ClubMonthPaymentDetailsProvider provider,
    List<ClubMember> members,
  ) async {
    final selected = await showModalBottomSheet<ClubMonthPaymentFilter>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ClubMonthPaymentFilterSheet(
        initialFilter: provider.filter,
        members: members,
      ),
    );
    if (selected == null || !context.mounted) return;
    setState(() => _visibleLimit = _pageSize);
    provider.applyFilter(selected);
  }

  void _openMemberPayments(
    BuildContext context,
    ClubProvider provider,
    ClubPayment payment,
  ) {
    final member = provider.memberById(payment.userId);
    Navigator.push<void>(
      context,
      CupertinoPageRoute(
        builder: (_) => ClubPaymentDetailsScreen(
          userId: payment.userId,
          fallbackName: member?.name,
          fallbackEmail: member?.email,
        ),
      ),
    );
  }
}
