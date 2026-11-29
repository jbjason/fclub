import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/feature/locker/data/models/locker_participant.dart';
import 'package:fclub/feature/locker/data/models/locker_transaction.dart';
import 'package:fclub/feature/locker/presentation/provider/locker_provider.dart';
import 'package:fclub/feature/locker/presentation/widgets/overview/locker_transaction_tile.dart';
import 'package:fclub/feature/locker/presentation/widgets/shared/locker_pagination_footer.dart';
import 'package:fclub/feature/locker/presentation/widgets/shared/locker_state_panel.dart';
import 'package:flutter/material.dart';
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

  void _loadMore() {
    if (_visibleCount >= widget.transactions.length) return;
    setState(() {
      _visibleCount = math.min(
        _visibleCount + widget.pageSize,
        widget.transactions.length,
      );
    });
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (notification.metrics.extentAfter <= 32 &&
        _visibleCount < widget.transactions.length) {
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
    final total = widget.transactions.length;
    final visibleCount = math.min(_visibleCount, total);

    final scrollView = NotificationListener<ScrollNotification>(
      onNotification: _onScrollNotification,
      child: CustomScrollView(
        key: const ValueKey('locker-scroll-view'),
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          if (widget.header != null)
            SliverPadding(
              padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 0),
              sliver: SliverToBoxAdapter(child: widget.header),
            ),
          if (widget.transactions.isEmpty)
            SliverPadding(
              padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 96.h),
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
                  final transaction = widget.transactions[index];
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
              padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 96.h),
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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }
}
