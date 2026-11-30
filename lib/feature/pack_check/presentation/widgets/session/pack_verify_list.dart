import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../provider/pack_check_provider.dart';
import '../pack_checklist_tile.dart';
import '../shared/pack_card_shell.dart';
import '../shared/pack_orbit_artwork.dart';
import '../shared/pack_pagination_footer.dart';

class PackVerifyList extends StatefulWidget {
  const PackVerifyList({
    super.key,
    required this.provider,
    this.header,
    this.pageSize = 12,
  });

  final PackCheckProvider provider;
  final Widget? header;
  final int pageSize;

  @override
  State<PackVerifyList> createState() => _PackVerifyListState();
}

class _PackVerifyListState extends State<PackVerifyList> {
  late int _visibleCount;

  @override
  void initState() {
    super.initState();
    _visibleCount = widget.pageSize;
  }

  @override
  void didUpdateWidget(covariant PackVerifyList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pageSize != widget.pageSize &&
        _visibleCount < widget.pageSize) {
      _visibleCount = widget.pageSize;
    }
  }

  void _loadMore(int total) {
    if (_visibleCount >= total) return;
    setState(() {
      _visibleCount = math.min(_visibleCount + widget.pageSize, total);
    });
  }

  bool _onScrollNotification(ScrollNotification notification, int total) {
    if (notification.metrics.extentAfter <= 32 && _visibleCount < total) {
      _loadMore(total);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final themeColors = context.appColors;
    final session = widget.provider.activeSession!;
    final items = session.items.where((item) => item.isPacked).toList()
      ..sort(
        (a, b) => a.isCheckedBack == b.isCheckedBack
            ? 0
            : a.isCheckedBack
            ? 1
            : -1,
      );

    final total = items.length;
    final visibleCount = math.min(_visibleCount, total);

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) =>
          _onScrollNotification(notification, total),
      child: CustomScrollView(
        key: const ValueKey('pack-verify-scroll-view'),
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          if (widget.header != null)
            SliverPadding(
              padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 8.h),
              sliver: SliverToBoxAdapter(child: widget.header),
            ),
          if (items.isEmpty)
            SliverPadding(
              padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 84.h),
              sliver: SliverToBoxAdapter(
                child: PackCardShell(
                  accent: themeColors.secondary,
                  padding: EdgeInsets.all(18.w),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PackOrbitArtwork(
                        icon: Icons.inventory_2_outlined,
                        accent: themeColors.secondary,
                        size: 56,
                      ),
                      SizedBox(height: 10.h),
                      Text(
                        'pack_no_packed_to_verify'.tr(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontFamily: MyString.rubikRegular,
                          fontSize: 11.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else ...[
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              sliver: SliverList.builder(
                itemCount: visibleCount,
                itemBuilder: (_, index) => PackChecklistTile(
                  item: items[index],
                  onToggle: () =>
                      widget.provider.toggleCheckedBack(items[index].id),
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 84.h),
              sliver: SliverToBoxAdapter(
                child: PackPaginationFooter(
                  shownCount: visibleCount,
                  totalCount: total,
                  onLoadMore: () => _loadMore(total),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
