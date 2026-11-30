import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/util/my_dialog.dart';
import 'package:fclub/feature/locker/data/models/locker_participant.dart';
import 'package:fclub/feature/locker/data/models/locker_transaction.dart';
import 'package:fclub/feature/locker/presentation/provider/locker_provider.dart';
import 'package:fclub/feature/locker/presentation/widgets/overview/locker_activity_filter_bar.dart';
import 'package:fclub/feature/locker/presentation/widgets/overview/locker_transaction_tile.dart';
import 'package:fclub/feature/locker/presentation/widgets/shared/locker_pagination_footer.dart';
import 'package:fclub/feature/locker/presentation/widgets/shared/locker_state_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class LockerTransactionList extends StatefulWidget {
  const LockerTransactionList({
    super.key,
    required this.transactions,
    required this.participants,
    this.header,
    this.onRefresh,
    this.pageSize = 12,
  });

  final List<LockerTransaction> transactions;
  final List<LockerParticipant> participants;
  final Widget? header;
  final Future<void> Function()? onRefresh;
  final int pageSize;

  @override
  State<LockerTransactionList> createState() => _LockerTransactionListState();
}

class _LockerTransactionListState extends State<LockerTransactionList> {
  late int _visibleCount;
  LockerTransactionFilter _filter = LockerTransactionFilter.all;

  @override
  void initState() {
    super.initState();
    _visibleCount = widget.pageSize;
  }

  @override
  void didUpdateWidget(covariant LockerTransactionList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pageSize != widget.pageSize &&
        _visibleCount < widget.pageSize) {
      _visibleCount = widget.pageSize;
    }
  }

  List<LockerTransaction> get _filteredTransactions {
    return switch (_filter) {
      LockerTransactionFilter.all => widget.transactions,
      LockerTransactionFilter.contribution =>
        widget.transactions
            .where((item) => item.type == LockerTransactionType.contribution)
            .toList(growable: false),
      LockerTransactionFilter.expense =>
        widget.transactions
            .where((item) => item.type == LockerTransactionType.expense)
            .toList(growable: false),
      LockerTransactionFilter.pending =>
        widget.transactions
            .where((item) => item.status == LockerTransactionStatus.pending)
            .toList(growable: false),
    };
  }

  void _selectFilter(LockerTransactionFilter next) {
    if (next == _filter) return;
    setState(() {
      _filter = next;
      _visibleCount = widget.pageSize;
    });
  }

  void _loadMore() {
    final total = _filteredTransactions.length;
    if (_visibleCount >= total) return;
    setState(() {
      _visibleCount = math.min(_visibleCount + widget.pageSize, total);
    });
  }

  bool _onScrollNotification(ScrollNotification notification) {
    final total = _filteredTransactions.length;
    if (notification.metrics.extentAfter <= 32 && _visibleCount < total) {
      _loadMore();
    }
    return false;
  }

  LockerParticipant? _findParticipant(String userId) {
    for (final candidate in widget.participants) {
      if (candidate.id == userId) return candidate;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LockerProvider>();
    final pendingCount = widget.transactions
        .where((item) => item.status == LockerTransactionStatus.pending)
        .length;
    final filtered = _filteredTransactions;
    final total = filtered.length;
    final visibleCount = math.min(_visibleCount, total);

    final scrollView = NotificationListener<ScrollNotification>(
      onNotification: _onScrollNotification,
      child: CustomScrollView(
        key: const ValueKey('locker-scroll-view'),
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          if (widget.onRefresh != null &&
              (defaultTargetPlatform == TargetPlatform.iOS ||
                  defaultTargetPlatform == TargetPlatform.macOS))
            CupertinoSliverRefreshControl(onRefresh: widget.onRefresh),
          if (widget.header != null)
            SliverPadding(
              padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 0),
              sliver: SliverToBoxAdapter(child: widget.header),
            ),
          if (widget.transactions.isNotEmpty)
            SliverPadding(
              padding: EdgeInsets.fromLTRB(12.w, 2.h, 12.w, 8.h),
              sliver: SliverToBoxAdapter(
                child: LockerActivityFilterBar(
                  selected: _filter,
                  pendingCount: pendingCount,
                  onChanged: _selectFilter,
                ),
              ),
            ),
          if (filtered.isEmpty)
            SliverPadding(
              padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 84.h),
              sliver: SliverToBoxAdapter(
                child: LockerStatePanel(
                  compact: true,
                  icon: Icons.receipt_long_outlined,
                  title: 'locker_no_transactions_title'.tr(),
                  message: 'locker_no_transactions_message'.tr(),
                ),
              ),
            )
          else ...[
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              sliver: SliverList.builder(
                itemCount: visibleCount,
                itemBuilder: (context, index) {
                  final transaction = filtered[index];
                  return LockerTransactionTile(
                    transaction: transaction,
                    participant: _findParticipant(transaction.userId),
                    canReview: provider.isAdmin,
                    isSubmitting: provider.isSubmitting,
                    onApprove: () => _review(
                      context,
                      transaction,
                      LockerTransactionStatus.approved,
                    ),
                    onReject: () => _review(
                      context,
                      transaction,
                      LockerTransactionStatus.rejected,
                    ),
                  );
                },
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 84.h),
              sliver: SliverToBoxAdapter(
                child: LockerPaginationFooter(
                  shownCount: visibleCount,
                  totalCount: total,
                  onLoadMore: _loadMore,
                ),
              ),
            ),
          ],
        ],
      ),
    );

    final onRefresh = widget.onRefresh;
    if (onRefresh == null) return scrollView;
    if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      return CupertinoScrollbar(child: scrollView);
    }
    return RefreshIndicator(onRefresh: onRefresh, child: scrollView);
  }

  Future<void> _review(
    BuildContext context,
    LockerTransaction transaction,
    LockerTransactionStatus status,
  ) async {
    try {
      await context.read<LockerProvider>().reviewTransaction(
        transaction.id,
        status,
      );
    } catch (error) {
      if (!context.mounted) return;
      final message = context.read<LockerProvider>().actionError ?? '$error';
      MyDialog().showFailedToast(context: context, msg: message);
    }
  }
}
