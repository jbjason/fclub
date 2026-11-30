import 'package:fclub/core/widgets/app_adaptive_refresh.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/feature/club/data/model/club_payment_filter.dart';
import 'package:fclub/feature/club/presentation/provider/club_provider.dart';
import 'package:fclub/feature/club/presentation/screens/club_details/club_payment_details_screen.dart';
import 'package:fclub/feature/club/presentation/widgets/club_widgets/club_payment_card.dart';
import 'package:fclub/feature/club/presentation/widgets/club_widgets/club_payment_filter_bar.dart';
import 'package:fclub/feature/club/presentation/widgets/shared/club_pagination_footer.dart';
import 'package:fclub/feature/club/presentation/widgets/shared/club_payment_review_actions.dart';
import 'package:fclub/feature/club/presentation/widgets/shared/club_state_panel.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class ClubPaymentHistoryTab extends StatefulWidget {
  const ClubPaymentHistoryTab({super.key});

  @override
  State<ClubPaymentHistoryTab> createState() => _ClubPaymentHistoryTabState();
}

class _ClubPaymentHistoryTabState extends State<ClubPaymentHistoryTab> {
  static const int _pageSize = 15;

  int _visibleLimit = _pageSize;

  void _loadMore(int totalCount) {
    if (_visibleLimit >= totalCount) return;
    setState(() {
      _visibleLimit = (_visibleLimit + _pageSize).clamp(0, totalCount);
    });
  }

  Future<void> _onFilterChanged(
    ClubProvider provider,
    ClubPaymentFilter nextFilter,
  ) async {
    setState(() => _visibleLimit = _pageSize);
    await provider.setFilter(nextFilter);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClubProvider>();
    final visiblePayments = provider.visibleFilteredPayments;
    final shownCount = visiblePayments.length.clamp(0, _visibleLimit);
    final paged = visiblePayments.take(shownCount).toList(growable: false);
    final hasNestedParent =
        context.findAncestorWidgetOfExactType<NestedScrollView>() != null;

    return NotificationListener<ScrollNotification>(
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
        onRefresh: () => provider.initialize(force: true),
        scrollView: CustomScrollView(
          key: const PageStorageKey<String>('club-payments-scroll'),
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            if (hasNestedParent)
              SliverOverlapInjector(
                handle: NestedScrollView.sliverOverlapAbsorberHandleFor(
                  context,
                ),
              ),
            SliverToBoxAdapter(
              child: ClubPaymentFilterBar(
                filter: provider.filter,
                members: provider.members,
                onChanged: (next) => _onFilterChanged(provider, next),
              ),
            ),
            if (provider.isFiltering)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CupertinoActivityIndicator()),
              )
            else if (visiblePayments.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: ClubStatePanel(
                  icon: provider.filter.isEmpty
                      ? Icons.receipt_long_rounded
                      : Icons.filter_alt_off_rounded,
                  title: provider.filter.isEmpty
                      ? 'club_payment_no_member_records'.tr()
                      : 'club_payment_no_filter_results'.tr(),
                  message: provider.filter.isEmpty
                      ? 'club_no_payments_yet'.tr()
                      : 'club_payment_no_filter_results_message'.tr(),
                  actionLabel: provider.filter.isEmpty
                      ? null
                      : 'club_clear_filters'.tr(),
                  onAction: provider.filter.isEmpty
                      ? null
                      : () => _onFilterChanged(
                          provider,
                          const ClubPaymentFilter(),
                        ),
                ),
              )
            else ...[
              SliverPadding(
                padding: EdgeInsets.fromLTRB(12.w, 2.h, 12.w, 8.h),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final payment = paged[index];
                    return ClubPaymentCard(
                      payment: payment,
                      member: provider.memberById(payment.userId),
                      isAdmin: provider.isAdmin,
                      onTap: () {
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
                      },
                      onStatusChanged: (status) =>
                          ClubPaymentReviewActions.updateStatus(
                            context,
                            payment,
                            status,
                          ),
                    );
                  }, childCount: paged.length),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 92.h),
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
    );
  }
}
