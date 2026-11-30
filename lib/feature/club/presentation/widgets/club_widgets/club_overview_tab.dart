import 'package:fclub/core/widgets/app_adaptive_refresh.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/feature/club/data/model/club_month_summary.dart';
import 'package:fclub/feature/club/presentation/provider/club_provider.dart';
import 'package:fclub/feature/club/presentation/screens/club_details/club_month_payment_details_screen.dart';
import 'package:fclub/feature/club/presentation/widgets/club_widgets/club_month_summary_card.dart';
import 'package:fclub/feature/club/presentation/widgets/shared/club_pagination_footer.dart';
import 'package:fclub/feature/club/presentation/widgets/shared/club_state_panel.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class ClubOverviewTab extends StatefulWidget {
  const ClubOverviewTab({super.key, required this.summaries});

  final List<ClubMonthSummary> summaries;

  @override
  State<ClubOverviewTab> createState() => _ClubOverviewTabState();
}

class _ClubOverviewTabState extends State<ClubOverviewTab> {
  static const int _pageSize = 12;

  int? _year;
  int _visibleLimit = _pageSize;

  void _selectYear(int? year) {
    if (_year == year) return;
    setState(() {
      _year = year;
      _visibleLimit = _pageSize;
    });
  }

  void _loadMore(int totalCount) {
    if (_visibleLimit >= totalCount) return;
    setState(() {
      _visibleLimit = (_visibleLimit + _pageSize).clamp(0, totalCount);
    });
  }

  @override
  Widget build(BuildContext context) {
    final years = widget.summaries.map((summary) => summary.month.year).toSet()
      ..add(DateTime.now().year);
    final sortedYears = years.toList()..sort((a, b) => b.compareTo(a));
    final filtered = _year == null
        ? widget.summaries
        : widget.summaries
              .where((summary) => summary.month.year == _year)
              .toList(growable: false);
    final shownCount = filtered.length.clamp(0, _visibleLimit);
    final paged = filtered.take(shownCount).toList(growable: false);
    final hasNestedParent =
        context.findAncestorWidgetOfExactType<NestedScrollView>() != null;

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification is ScrollUpdateNotification &&
            notification.metrics.pixels >=
                notification.metrics.maxScrollExtent - 160 &&
            shownCount < filtered.length) {
          _loadMore(filtered.length);
        }
        return false;
      },
      child: AppAdaptiveRefresh(
        onRefresh: () => context.read<ClubProvider>().initialize(force: true),
        scrollView: CustomScrollView(
          key: const PageStorageKey<String>('club-overview-scroll'),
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
              child: SizedBox(
                height: 44.h.clamp(40.0, 50.0),
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  children: [
                    ChoiceChip(
                      label: Text('club_filter_all_years'.tr()),
                      selected: _year == null,
                      visualDensity: VisualDensity.compact,
                      onSelected: (_) => _selectYear(null),
                    ),
                    ...sortedYears.map(
                      (year) => Padding(
                        padding: EdgeInsets.only(left: 7.w),
                        child: ChoiceChip(
                          label: Text('$year'),
                          selected: _year == year,
                          visualDensity: VisualDensity.compact,
                          onSelected: (_) => _selectYear(year),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (filtered.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: ClubStatePanel(
                  icon: Icons.calendar_view_month_rounded,
                  title: 'club_no_monthly_data'.tr(),
                  message: 'club_no_monthly_data_message'.tr(),
                ),
              )
            else ...[
              SliverPadding(
                padding: EdgeInsets.fromLTRB(12.w, 4.h, 12.w, 8.h),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final summary = paged[index];
                    return ClubMonthSummaryCard(
                      summary: summary,
                      onTap: () => Navigator.push<void>(
                        context,
                        CupertinoPageRoute(
                          builder: (_) => ClubMonthPaymentDetailsScreen(
                            month: summary.month,
                          ),
                        ),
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
                    totalCount: filtered.length,
                    onLoadMore: () => _loadMore(filtered.length),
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
