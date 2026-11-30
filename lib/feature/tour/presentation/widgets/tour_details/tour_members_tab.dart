import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/widgets/app_pagination_footer.dart';
import 'package:fclub/feature/tour/data/models/tour_participant.dart';
import 'package:fclub/feature/tour/data/models/tour_summary.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_empty_state.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_member_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TourMembersTab extends StatefulWidget {
  const TourMembersTab({
    super.key,
    required this.members,
    required this.summary,
    required this.onEditPaidToManager,
  });

  final List<TourParticipant> members;
  final TourSummary summary;
  final void Function(TourParticipant member) onEditPaidToManager;

  @override
  State<TourMembersTab> createState() => _TourMembersTabState();
}

class _TourMembersTabState extends State<TourMembersTab> {
  static const _pageSize = 12;
  int _visibleCount = _pageSize;

  void _loadMore() {
    if (_visibleCount >= widget.members.length) return;
    setState(() {
      _visibleCount = math.min(
        _visibleCount + _pageSize,
        widget.members.length,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.members.isEmpty) {
      return TourEmptyState(
        icon: Icons.people_rounded,
        message: 'tour_no_members'.tr(),
      );
    }

    final shownCount = math.min(_visibleCount, widget.members.length);
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.depth == 0 &&
            notification.metrics.extentAfter <= 32 &&
            _visibleCount < widget.members.length) {
          _loadMore();
        }
        return false;
      },
      child: Scrollbar(
        child: ListView.builder(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
          itemCount: shownCount + 1,
          itemBuilder: (context, index) {
            if (index == shownCount) {
              return AppPaginationFooter(
                buttonKey: const ValueKey('tour-members-load-more'),
                shownCount: shownCount,
                totalCount: widget.members.length,
                onLoadMore: _loadMore,
              );
            }
            final member = widget.members[index];
            final balance = widget.summary.memberBalances.firstWhere(
              (b) => b.memberId == member.id,
            );
            return TourMemberCard(
              member: member,
              balance: balance,
              onTap: () => widget.onEditPaidToManager(member),
            );
          },
        ),
      ),
    );
  }
}
