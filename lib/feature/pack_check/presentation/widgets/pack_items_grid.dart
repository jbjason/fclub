import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/widgets/app_adaptive_dialog.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../data/model/pack_item.dart';
import '../provider/pack_check_provider.dart';
import 'pack_item_card.dart';
import 'shared/pack_card_shell.dart';
import 'shared/pack_orbit_artwork.dart';
import 'shared/pack_pagination_footer.dart';

class PackItemsGrid extends StatefulWidget {
  const PackItemsGrid({super.key, this.header, this.pageSize = 16});

  final Widget? header;
  final int pageSize;

  @override
  State<PackItemsGrid> createState() => _PackItemsGridState();
}

class _PackItemsGridState extends State<PackItemsGrid> {
  late int _visibleCount;

  @override
  void initState() {
    super.initState();
    _visibleCount = widget.pageSize;
  }

  @override
  void didUpdateWidget(covariant PackItemsGrid oldWidget) {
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
    final provider = context.watch<PackCheckProvider>();
    final session = provider.activeSession;
    if (session == null) return const SizedBox.shrink();

    final themeColors = context.appColors;
    final items = session.items;
    final total = items.length;
    final visibleCount = math.min(_visibleCount, total);

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) =>
          _onScrollNotification(notification, total),
      child: CustomScrollView(
        key: const ValueKey('pack-items-scroll-view'),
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
                  accent: themeColors.primary,
                  padding: EdgeInsets.all(18.w),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PackOrbitArtwork(
                        icon: Icons.inventory_2_outlined,
                        accent: themeColors.primary,
                        size: 56,
                      ),
                      SizedBox(height: 10.h),
                      Text(
                        'pack_no_items_found'.tr(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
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
              sliver: SliverGrid.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 8.w,
                  mainAxisSpacing: 8.h,
                  childAspectRatio: 0.86,
                ),
                itemCount: visibleCount,
                itemBuilder: (_, index) {
                  final item = items[index];
                  return PackItemCard(
                    item: item,
                    onTap: () => provider.togglePacked(item.id),
                    onLongPress: item.isCustom
                        ? () => _confirmDelete(context, provider, item)
                        : null,
                  );
                },
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(12.w, 4.h, 12.w, 84.h),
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

  Future<void> _confirmDelete(
    BuildContext context,
    PackCheckProvider provider,
    PackItem item,
  ) async {
    final confirmed = await AppAdaptiveDialog.confirm(
      context,
      title: 'pack_remove_item_title'.tr(namedArgs: {'name': item.name}),
      message: 'pack_remove_item_body'.tr(),
      cancelLabel: 'cancel'.tr(),
      confirmLabel: 'delete'.tr(),
      destructive: true,
    );
    if (confirmed == true) await provider.removeCustomItem(item.id);
  }
}
