import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/feature/kurbani/data/models/kurbani_participant.dart';
import 'package:fclub/feature/kurbani/presentation/provider/kurbani_event_provider.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/details/kurbani_empty_state.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/details/settlement/kurbani_balance_tile.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/details/settlement/kurbani_settlement_overview.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/shared/kurbani_paginated_tab_view.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/shared/kurbani_section_header.dart';
import 'package:flutter/material.dart';

class KurbaniSettlementTab extends StatelessWidget {
  const KurbaniSettlementTab({super.key, required this.provider});

  final KurbaniEventProvider provider;

  @override
  Widget build(BuildContext context) {
    final summary = provider.summary;
    final balances = summary.memberBalances;
    return KurbaniPaginatedTabView(
      storageKey: 'kurbani-settlement-scroll',
      onRefresh: provider.initialize,
      topContent: KurbaniSettlementOverview(summary: summary),
      header: KurbaniSectionHeader(
        title: 'kurbani_member_settlement'.tr(),
        subtitle: 'kurbani_member_settlement_hint'.tr(),
        icon: Icons.balance_rounded,
        accent: MyColor.primary,
      ),
      itemCount: balances.length,
      itemBuilder: (context, index) {
        final balance = balances[index];
        return KurbaniBalanceTile(
          balance: balance,
          participant: _participant(balance.memberId),
        );
      },
      emptyWidget: KurbaniEmptyState(
        icon: Icons.people_outline_rounded,
        title: 'kurbani_no_participants_title'.tr(),
        message: 'kurbani_no_participants_message'.tr(),
      ),
    );
  }

  KurbaniParticipant? _participant(String id) {
    for (final participant in provider.participants) {
      if (participant.id == id) return participant;
    }
    return null;
  }
}
