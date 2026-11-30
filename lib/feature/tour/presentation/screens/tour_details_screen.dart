import 'package:fclub/core/widgets/app_activity_indicator.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/widgets/feature_ambient_background.dart';
import 'package:fclub/core/navigation/app_adaptive_route.dart';
import 'package:fclub/core/util/my_dialog.dart';
import 'package:fclub/feature/tour/data/models/tour_participant.dart';
import 'package:fclub/feature/tour/presentation/provider/tour_event_provider.dart';
import 'package:fclub/feature/tour/presentation/screens/tour_summary_screen.dart';
import 'package:fclub/feature/tour/presentation/widgets/shared/tour_state_panel.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_add_expense_sheet.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_add_extra_payment_sheet.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_add_personal_expense_sheet.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_budget_dialog.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_budget_meter.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_cost_manage_fab.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_cost_action_sheet.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_expenses_tab.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_member_manage_sheet.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_member_payment_dialog.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_members_tab.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_manage_app_bar.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_payments_tab.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_stat_card.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_tab_bar_header_delegate.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_section_control.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class TourDetailsScreen extends StatefulWidget {
  const TourDetailsScreen({super.key});
  @override
  State<TourDetailsScreen> createState() => _TourDetailsScreenState();
}

class _TourDetailsScreenState extends State<TourDetailsScreen> {
  int _selectedSection = 0;
  bool get _isApple =>
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<TourEventProvider>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TourEventProvider>();
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: TourManageAppBar(
        title: provider.tourName,
        canEdit: provider.canEdit,
        onManageParticipants: _openParticipants,
        onEditBudget: () => _editBudget(provider),
        onOpenSummary: _openSummary,
        onAddRecord:
            _isApple && provider.canAddPersonalExpense && !provider.isLoading
            ? () => showTourCostActionSheet(
                context,
                canManageShared: provider.canEdit,
                onAddExpense: () => showAddExpenseSheet(context),
                onAddPersonalExpense: () =>
                    showAddPersonalExpenseSheet(context),
                onAddExtraPayment: () => showAddExtraPaymentSheet(context),
              )
            : null,
      ),
      body: SafeArea(
        child: FeatureAmbientBackground(
          accent: MyColor.secondary,
          secondaryAccent: MyColor.primary,
          child: _body(provider),
        ),
      ),
      floatingActionButton:
          !_isApple && provider.canAddPersonalExpense && !provider.isLoading
          ? TourCostManageFab(
              canManageShared: provider.canEdit,
              onAddExpense: () => showAddExpenseSheet(context),
              onAddPersonalExpense: () => showAddPersonalExpenseSheet(context),
              onAddExtraPayment: () => showAddExtraPaymentSheet(context),
            )
          : null,
    );
  }

  Widget _body(TourEventProvider provider) {
    if (provider.isLoading) {
      return const Center(child: AppActivityIndicator());
    }
    if (provider.loadError != null) {
      return TourStatePanel(
        icon: Icons.cloud_off_rounded,
        title: 'tour_load_error_title'.tr(),
        message: provider.loadError!.tr(),
        actionLabel: 'group_retry'.tr(),
        onAction: provider.initialize,
      );
    }
    if (!provider.canAccess) {
      return TourStatePanel(
        icon: Icons.lock_outline_rounded,
        title: 'project_access_required'.tr(),
        message: 'tour_access_required'.tr(),
      );
    }

    final summary = provider.summary;
    return NestedScrollView(
      headerSliverBuilder: (context, _) => [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(12.w, 16.h, 12.w, 8.h),
            child: Row(
              children: [
                TourStatCard(
                  label: 'collected'.tr(),
                  amount: summary.totalCollected,
                  icon: Icons.savings_rounded,
                  color: MyColor.success,
                ),
                SizedBox(width: 9.w),
                TourStatCard(
                  label: 'spent'.tr(),
                  amount: summary.totalSpent,
                  icon: Icons.local_activity_rounded,
                  color: MyColor.warning,
                ),
                SizedBox(width: 9.w),
                TourStatCard(
                  label: 'balance'.tr(),
                  amount: summary.balance,
                  icon: Icons.account_balance_wallet_rounded,
                  color: summary.balance >= 0
                      ? MyColor.secondary
                      : MyColor.error,
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(12.w, 4.h, 12.w, 14.h),
            child: TourBudgetMeter(
              budget: provider.decidedBudget,
              spent: summary.totalSpent,
              progress: summary.budgetProgress,
              isOverBudget: summary.isOverBudget,
            ),
          ),
        ),
        SliverPersistentHeader(
          pinned: true,
          delegate: TourTabBarHeaderDelegate(
            TourSectionControl(
              selected: _selectedSection,
              onChanged: (value) => setState(() => _selectedSection = value),
            ),
            height: 54.h,
          ),
        ),
      ],
      body: switch (_selectedSection) {
        0 => TourExpensesTab(
          key: const ValueKey('expenses'),
          expenses: provider.expenses,
          personalExpenses: provider.personalExpenses,
          members: provider.members,
          personalLoading: provider.isLoadingPersonalExpenses,
          personalError: provider.personalExpensesError,
          onDelete: provider.canEdit ? _deleteExpense : null,
          onDeletePersonal: provider.canAddPersonalExpense
              ? _deletePersonalExpense
              : null,
        ),
        1 => TourPaymentsTab(
          key: const ValueKey('payments'),
          payments: provider.extraPayments,
          members: provider.members,
          onDelete: provider.canEdit ? _deletePayment : null,
        ),
        _ => TourMembersTab(
          key: const ValueKey('members'),
          members: provider.members,
          summary: summary,
          onEditPaidToManager: provider.canEdit
              ? (member) => _editParticipantPayment(provider, member)
              : (_) {},
        ),
      },
    );
  }

  void _openParticipants() {
    final provider = context.read<TourEventProvider>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: .64),
      builder: (_) => ChangeNotifierProvider.value(
        value: provider,
        child: const TourMemberManageSheet(),
      ),
    );
  }

  void _openSummary() {
    final provider = context.read<TourEventProvider>();
    Navigator.push<void>(
      context,
      appAdaptiveRoute<void>(
        builder: (_) => ChangeNotifierProvider.value(
          value: provider,
          child: const TourSummaryScreen(),
        ),
      ),
    );
  }

  Future<void> _editBudget(TourEventProvider provider) async {
    final amount =
        await (_isApple ? showCupertinoDialog<double> : showDialog<double>)(
          context: context,
          builder: (_) =>
              TourBudgetDialog(initialValue: provider.decidedBudget),
        );
    if (amount != null && mounted) {
      await _run(() => provider.updateBudget(amount));
    }
  }

  Future<void> _editParticipantPayment(
    TourEventProvider provider,
    TourParticipant member,
  ) async {
    final amount =
        await (_isApple ? showCupertinoDialog<double> : showDialog<double>)(
          context: context,
          builder: (_) => TourMemberPaymentDialog(member: member),
        );
    if (amount != null && mounted) {
      await _run(() => provider.updateParticipantPayment(member.id, amount));
    }
  }

  void _deleteExpense(String expenseId) {
    _run(() => context.read<TourEventProvider>().deleteExpense(expenseId));
  }

  void _deletePersonalExpense(String expenseId) {
    _run(
      () => context.read<TourEventProvider>().deletePersonalExpense(expenseId),
    );
  }

  void _deletePayment(String paymentId) {
    _run(() => context.read<TourEventProvider>().deleteExtraPayment(paymentId));
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      if (!mounted) return;
      final key = context.read<TourEventProvider>().actionError;
      MyDialog().showFailedToast(
        msg: (key ?? 'tour_error_unknown').tr(),
        context: context,
      );
    }
  }
}
