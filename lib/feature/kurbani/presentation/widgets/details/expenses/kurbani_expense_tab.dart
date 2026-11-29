import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/util/currency_formatter.dart';
import 'package:fclub/feature/kurbani/presentation/provider/kurbani_event_provider.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/details/expenses/kurbani_expense_tile.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/details/kurbani_empty_state.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/shared/kurbani_paginated_tab_view.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/shared/kurbani_section_header.dart';
import 'package:flutter/material.dart';

class KurbaniExpenseTab extends StatelessWidget {
  const KurbaniExpenseTab({
    super.key,
    required this.provider,
    required this.onDelete,
  });

  final KurbaniEventProvider provider;
  final ValueChanged<String> onDelete;

  @override
  Widget build(BuildContext context) {
    final expenses = provider.expenses;
    return KurbaniPaginatedTabView(
      storageKey: 'kurbani-expenses-scroll',
      onRefresh: provider.initialize,
      header: KurbaniSectionHeader(
        title: 'kurbani_expense_ledger'.tr(),
        subtitle: 'kurbani_expense_total'.tr(
          namedArgs: {
            'count': '${expenses.length}',
            'amount': CurrencyFormatter.format(provider.summary.totalSpent),
          },
        ),
        icon: Icons.receipt_long_rounded,
        accent: MyColor.secondary,
      ),
      itemCount: expenses.length,
      itemBuilder: (context, index) {
        final expense = expenses[index];
        return KurbaniExpenseTile(
          expense: expense,
          participants: provider.participants,
          onDelete: provider.canEdit ? () => onDelete(expense.id) : null,
        );
      },
      emptyWidget: KurbaniEmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'kurbani_no_expenses_title'.tr(),
        message: provider.canEdit
            ? 'kurbani_no_expenses_admin'.tr()
            : 'kurbani_no_expenses_member'.tr(),
      ),
    );
  }
}
