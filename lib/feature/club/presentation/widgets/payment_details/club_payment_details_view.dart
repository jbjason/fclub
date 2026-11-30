import 'package:fclub/core/widgets/app_adaptive_refresh.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/feature/club/data/model/club_member_payment_filter.dart';
import 'package:fclub/feature/club/presentation/provider/club_payment_details_provider.dart';
import 'package:fclub/feature/club/presentation/provider/club_provider.dart';
import 'package:fclub/feature/club/presentation/widgets/payment_details/club_member_payment_hero.dart';
import 'package:fclub/feature/club/presentation/widgets/payment_details/club_payment_detail_tile.dart';
import 'package:fclub/feature/club/presentation/widgets/payment_details/club_payment_details_filter_bar.dart';
import 'package:fclub/feature/club/presentation/widgets/payment_details/club_payment_details_filter_sheet.dart';
import 'package:fclub/feature/club/presentation/widgets/shared/club_pagination_footer.dart';
import 'package:fclub/feature/club/presentation/widgets/shared/club_state_panel.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class ClubPaymentDetailsView extends StatefulWidget {
  const ClubPaymentDetailsView({
    super.key,
    required this.userId,
    this.fallbackName,
    this.fallbackEmail,
  });

  final String userId;
  final String? fallbackName;
  final String? fallbackEmail;

  @override
  State<ClubPaymentDetailsView> createState() => _ClubPaymentDetailsViewState();
}

class _ClubPaymentDetailsViewState extends State<ClubPaymentDetailsView> {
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
    final detailsProvider = context.watch<ClubPaymentDetailsProvider>();
    final member = clubProvider.memberById(widget.userId);
    final accessiblePayments = clubProvider.visiblePayments;
    final allPayments = detailsProvider.memberPayments(accessiblePayments);
    final visiblePayments = detailsProvider.filteredPayments(
      accessiblePayments,
    );
    final shownCount = visiblePayments.length.clamp(0, _visibleLimit);
    final paged = visiblePayments.take(shownCount).toList(growable: false);
    final summary = detailsProvider.summary(accessiblePayments);
    final displayName = member?.name.trim().isNotEmpty == true
        ? member!.name.trim()
        : widget.fallbackName?.trim().isNotEmpty == true
        ? widget.fallbackName!.trim()
        : 'club_former_member'.tr();
    final email = member?.email.trim().isNotEmpty == true
        ? member!.email.trim()
        : widget.fallbackEmail?.trim() ?? '';

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(title: Text('club_member_payments_title'.tr())),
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
                  child: ClubMemberPaymentHero(
                    userId: widget.userId,
                    name: displayName,
                    email: email,
                    summary: summary,
                  ),
                ),
                SliverToBoxAdapter(
                  child: ClubPaymentDetailsFilterBar(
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
                    onMoreFilters: () => _showFilters(
                      context,
                      detailsProvider,
                      detailsProvider.availableMonths(accessiblePayments),
                    ),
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
                          ? Icons.receipt_long_rounded
                          : Icons.filter_alt_off_rounded,
                      title: detailsProvider.filter.isEmpty
                          ? 'club_payment_no_member_records'.tr()
                          : 'club_payment_no_filter_results'.tr(),
                      message: detailsProvider.filter.isEmpty
                          ? 'club_payment_no_member_records_message'.tr()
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
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 8.h),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        return Padding(
                          padding: EdgeInsets.only(bottom: 9.h),
                          child: ClubPaymentDetailTile(payment: paged[index]),
                        );
                      }, childCount: paged.length),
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
    ClubPaymentDetailsProvider provider,
    List<String> availableMonths,
  ) async {
    final selected = await showModalBottomSheet<ClubMemberPaymentFilter>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ClubPaymentDetailsFilterSheet(
        initialFilter: provider.filter,
        availableMonths: availableMonths,
      ),
    );
    if (selected == null || !context.mounted) return;
    setState(() => _visibleLimit = _pageSize);
    provider.applyFilter(selected);
  }
}
