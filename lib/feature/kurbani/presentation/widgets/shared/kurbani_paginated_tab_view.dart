import 'package:fclub/core/widgets/app_adaptive_refresh.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/shared/kurbani_pagination_footer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Shared scrollable & paginated tab body compatible with [NestedScrollView].
class KurbaniPaginatedTabView extends StatefulWidget {
  const KurbaniPaginatedTabView({
    super.key,
    required this.storageKey,
    required this.header,
    required this.itemCount,
    required this.itemBuilder,
    required this.emptyWidget,
    required this.onRefresh,
    this.topContent,
    this.pageSize = 12,
  });

  final String storageKey;
  final Widget? topContent;
  final Widget header;
  final int itemCount;
  final Widget Function(BuildContext context, int index) itemBuilder;
  final Widget emptyWidget;
  final Future<void> Function() onRefresh;
  final int pageSize;

  @override
  State<KurbaniPaginatedTabView> createState() =>
      _KurbaniPaginatedTabViewState();
}

class _KurbaniPaginatedTabViewState extends State<KurbaniPaginatedTabView> {
  late int _visibleLimit = widget.pageSize;

  void _loadMore() {
    if (_visibleLimit >= widget.itemCount) return;
    setState(() {
      _visibleLimit = (_visibleLimit + widget.pageSize).clamp(
        0,
        widget.itemCount,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalCount = widget.itemCount;
    final shownCount = totalCount.clamp(0, _visibleLimit);
    final hasNestedParent =
        context.findAncestorWidgetOfExactType<NestedScrollView>() != null;

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification is ScrollUpdateNotification &&
            notification.metrics.pixels >=
                notification.metrics.maxScrollExtent - 160 &&
            shownCount < totalCount) {
          _loadMore();
        }
        return false;
      },
      child: AppAdaptiveRefresh(
        onRefresh: widget.onRefresh,
        scrollView: CustomScrollView(
          key: PageStorageKey<String>(widget.storageKey),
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
            SliverPadding(
              padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.topContent != null) ...[
                      widget.topContent!,
                      SizedBox(height: 14.h),
                    ],
                    widget.header,
                    SizedBox(height: 10.h),
                  ],
                ),
              ),
            ),
            if (totalCount == 0)
              SliverPadding(
                padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 96.h),
                sliver: SliverToBoxAdapter(child: widget.emptyWidget),
              )
            else ...[
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                sliver: SliverList.builder(
                  itemCount: shownCount,
                  itemBuilder: (context, index) => Padding(
                    padding: EdgeInsets.only(bottom: 8.h),
                    child: widget.itemBuilder(context, index),
                  ),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 96.h),
                sliver: SliverToBoxAdapter(
                  child: KurbaniPaginationFooter(
                    shownCount: shownCount,
                    totalCount: totalCount,
                    onLoadMore: _loadMore,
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
