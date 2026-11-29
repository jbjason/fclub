import 'package:fclub/feature/tour/data/models/tour_participant.dart';
import 'package:fclub/feature/tour/data/models/tour_summary.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_empty_state.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_member_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TourMembersTab extends StatelessWidget {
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
  Widget build(BuildContext context) {
    if (members.isEmpty) {
      return const TourEmptyState(
        icon: Icons.people_rounded,
        message: 'No members yet.',
      );
    }

    return Scrollbar(
      child: ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
        itemCount: members.length,
        itemBuilder: (context, index) {
          final member = members[index];
          final balance = summary.memberBalances.firstWhere(
            (b) => b.memberId == member.id,
          );
          return TourMemberCard(
            member: member,
            balance: balance,
            onTap: () => onEditPaidToManager(member),
          );
        },
      ),
    );
  }
}
