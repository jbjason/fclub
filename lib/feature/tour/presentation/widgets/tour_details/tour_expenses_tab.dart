import 'dart:math' as math;

import 'package:fclub/core/widgets/app_activity_indicator.dart';
import 'package:fclub/core/widgets/app_pagination_footer.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/core/util/list_extensions.dart';
import 'package:fclub/feature/tour/data/models/tour_expense.dart';
import 'package:fclub/feature/tour/data/models/tour_participant.dart';
import 'package:fclub/feature/tour/data/models/tour_personal_expense.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_empty_state.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_expense_filter.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_expense_tile.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_personal_expense_tile.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_spending_overview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TourExpensesTab extends StatefulWidget {
  const TourExpensesTab({
    super.key,
    required this.expenses,
    required this.personalExpenses,
    required this.members,
    required this.personalLoading,
    this.personalError,
    this.onDelete,
    this.onDeletePersonal,
  });

  final List<TourExpense> expenses;
  final List<TourPersonalExpense> personalExpenses;
  final List<TourParticipant> members;
  final bool personalLoading;
  final String? personalError;
  final void Function(String expenseId)? onDelete;
  final void Function(String expenseId)? onDeletePersonal;

  @override
  State<TourExpensesTab> createState() => _TourExpensesTabState();
}

class _TourExpensesTabState extends State<TourExpensesTab> {
  static const _pageSize = 12;
  TourExpenseView _view = TourExpenseView.all;
  int _visibleCount = _pageSize;

  void _loadMore(int total) {
    if (_visibleCount >= total) return;
    setState(() => _visibleCount = math.min(_visibleCount + _pageSize, total));
  }

  List<_Entry> get _entries {
    final entries = <_Entry>[
      if (_view != TourExpenseView.personal)
        ...widget.expenses.map((expense) => _Entry.shared(expense)),
      if (_view != TourExpenseView.shared)
        ...widget.personalExpenses.map((expense) => _Entry.personal(expense)),
    ];
    entries.sort((a, b) => b.date.compareTo(a.date));
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    final entries = _entries;
    final colors = Theme.of(context).colorScheme;
    final sharedTotal = widget.expenses.fold<double>(
      0,
      (sum, expense) => sum + expense.amount,
    );
    final personalTotal = widget.personalExpenses.fold<double>(
      0,
      (sum, expense) => sum + expense.amount,
    );
    DateTime? previousDay;
    final itemWidgets = <Widget>[];
    final shownCount = math.min(_visibleCount, entries.length);
    for (final entry in entries.take(shownCount)) {
      if (previousDay == null || !_sameDay(previousDay, entry.date)) {
        itemWidgets.add(
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            child: Text(
              DateFormat.yMMMd(context.locale.languageCode).format(entry.date),
              style: TextStyle(
                fontFamily: MyString.poppinsMedium,
                fontWeight: FontWeight.w600,
                fontSize: 12.sp,
                color: colors.outline,
              ),
            ),
          ),
        );
      }
      if (entry.sharedExpense case final expense?) {
        itemWidgets.add(
          TourExpenseTile(
            expense: expense,
            payer: expense.paidByAllMembers
                ? null
                : widget.members.firstWhereOrNull(
                    (member) => member.id == expense.paidByMemberId,
                  ),
            totalMemberCount: widget.members.length,
            onDelete: widget.onDelete == null
                ? null
                : () => widget.onDelete!(expense.id),
          ),
        );
      } else if (entry.personalExpense case final expense?) {
        itemWidgets.add(
          TourPersonalExpenseTile(
            expense: expense,
            onDelete: widget.onDeletePersonal == null
                ? null
                : () => widget.onDeletePersonal!(expense.id),
          ),
        );
      }
      previousDay = entry.date;
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.depth == 0 &&
            notification.metrics.extentAfter <= 32 &&
            _visibleCount < entries.length) {
          _loadMore(entries.length);
        }
        return false;
      },
      child: Scrollbar(
        child: ListView(
          padding: EdgeInsets.fromLTRB(12.w, 16.h, 12.w, 100.h),
          children: [
            TourSpendingOverview(
              sharedTotal: sharedTotal,
              personalTotal: personalTotal,
              personalLoading:
                  widget.personalLoading || widget.personalError != null,
            ),
            SizedBox(height: 14.h),
            TourExpenseFilter(
              selected: _view,
              onChanged: (view) => setState(() {
                _view = view;
                _visibleCount = _pageSize;
              }),
            ),
            if (_view != TourExpenseView.shared &&
                widget.personalError != null) ...[
              SizedBox(height: 12.h),
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: colors.errorContainer,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  widget.personalError!.tr(),
                  style: TextStyle(
                    fontFamily: MyString.poppinsRegular,
                    fontSize: 11.sp,
                    color: colors.onErrorContainer,
                  ),
                ),
              ),
            ],
            if (_view != TourExpenseView.shared && widget.personalLoading) ...[
              SizedBox(height: 14.h),
              const Center(child: AppActivityIndicator()),
            ],
            SizedBox(height: 12.h),
            if (entries.isEmpty && !widget.personalLoading)
              SizedBox(
                height: 180.h,
                child: TourEmptyState(
                  icon: _view == TourExpenseView.personal
                      ? Icons.shopping_bag_outlined
                      : Icons.receipt_long_rounded,
                  message:
                      (_view == TourExpenseView.personal
                              ? 'tour_no_personal_expenses'
                              : 'tour_no_expenses')
                          .tr(),
                ),
              ),
            ...itemWidgets,
            AppPaginationFooter(
              buttonKey: const ValueKey('tour-expenses-load-more'),
              shownCount: shownCount,
              totalCount: entries.length,
              onLoadMore: () => _loadMore(entries.length),
            ),
          ],
        ),
      ),
    );
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _Entry {
  _Entry.shared(TourExpense expense)
    : sharedExpense = expense,
      personalExpense = null,
      date = expense.createdAt;

  _Entry.personal(TourPersonalExpense expense)
    : sharedExpense = null,
      personalExpense = expense,
      date = expense.createdAt;

  final TourExpense? sharedExpense;
  final TourPersonalExpense? personalExpense;
  final DateTime date;
}
