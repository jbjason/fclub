import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/widgets/app_adaptive_dialog.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../data/model/pack_session.dart';
import '../provider/pack_check_provider.dart';
import 'pack_history_tile.dart';
import 'shared/pack_card_shell.dart';
import 'shared/pack_orbit_artwork.dart';
import 'shared/pack_pagination_footer.dart';
import 'shared/pack_section_header.dart';

class PackHistoryView extends StatefulWidget {
  const PackHistoryView({
    super.key,
    this.header,
    this.onCreateNew,
    this.onView,
    this.onDelete,
    this.pageSize = 12,
  });

  final Widget? header;
  final VoidCallback? onCreateNew;
  final void Function(PackSession)? onView;
  final void Function(String id)? onDelete;
  final int pageSize;

  @override
  State<PackHistoryView> createState() => _PackHistoryViewState();
}

class _PackHistoryViewState extends State<PackHistoryView> {
  late int _visibleCount;

  @override
  void initState() {
    super.initState();
    _visibleCount = widget.pageSize;
  }

  @override
  void didUpdateWidget(covariant PackHistoryView oldWidget) {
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
    final history = provider.history;
    final total = history.length;
    final visibleCount = math.min(_visibleCount, total);

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) =>
          _onScrollNotification(notification, total),
      child: CustomScrollView(
        key: const ValueKey('pack-history-scroll-view'),
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          if (widget.header != null)
            SliverPadding(
              padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 0),
              sliver: SliverToBoxAdapter(child: widget.header),
            ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 0),
            sliver: SliverToBoxAdapter(
              child: _CreateSessionButton(onTap: widget.onCreateNew),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(12.w, 14.h, 12.w, 8.h),
            sliver: SliverToBoxAdapter(
              child: PackSectionHeader(
                title: 'pack_past_sessions'.tr(),
                trailingLabel: history.isEmpty
                    ? null
                    : 'pack_clear_history'.tr(),
                onTrailingTap: history.isEmpty
                    ? null
                    : () => _confirmClearHistory(context, provider),
              ),
            ),
          ),
          if (history.isEmpty)
            SliverPadding(
              padding: EdgeInsets.fromLTRB(12.w, 4.h, 12.w, 24.h),
              sliver: const SliverToBoxAdapter(child: _EmptyHistory()),
            )
          else ...[
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              sliver: SliverList.builder(
                itemCount: visibleCount,
                itemBuilder: (_, index) => PackHistoryTile(
                  session: history[index],
                  onView: widget.onView == null
                      ? null
                      : () => widget.onView!(history[index]),
                  onDelete: widget.onDelete == null
                      ? null
                      : () => widget.onDelete!(history[index].id),
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 24.h),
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

  Future<void> _confirmClearHistory(
    BuildContext context,
    PackCheckProvider provider,
  ) async {
    final confirmed = await AppAdaptiveDialog.confirm(
      context,
      title: 'pack_clear_history_title'.tr(),
      message: 'pack_clear_history_body'.tr(),
      cancelLabel: 'cancel'.tr(),
      confirmLabel: 'pack_clear'.tr(),
      destructive: true,
    );
    if (confirmed == true) await provider.clearHistory();
  }
}

class _CreateSessionButton extends StatelessWidget {
  const _CreateSessionButton({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final themeColors = context.appColors;
    final radius = BorderRadius.circular(15.r);

    return Opacity(
      opacity: onTap == null ? 0.50 : 1,
      child: Container(
        width: double.infinity,
        height: 46.h,
        decoration: BoxDecoration(
          gradient: themeColors.actionGradient,
          borderRadius: radius,
          boxShadow: onTap == null
              ? null
              : [
                  BoxShadow(
                    color: themeColors.primary.withValues(alpha: 0.22),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: FilledButton.icon(
          onPressed: onTap,
          style: FilledButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            shape: RoundedRectangleBorder(borderRadius: radius),
          ),
          icon: Icon(
            onTap == null ? Icons.lock_outline_rounded : Icons.add_rounded,
            size: 18.r,
          ),
          label: Text(
            onTap == null
                ? 'pack_finish_active_first'.tr()
                : 'pack_start_session'.tr(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: MyString.poppinsBold,
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final themeColors = context.appColors;
    final accent = themeColors.isDark
        ? themeColors.secondary
        : themeColors.primary;

    return PackCardShell(
      accent: accent,
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 18.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PackOrbitArtwork(
            icon: Icons.travel_explore_rounded,
            accent: accent,
            size: 56,
          ),
          SizedBox(height: 10.h),
          Text(
            'pack_no_past_sessions'.tr(),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurface,
              fontFamily: MyString.poppinsBold,
              fontSize: 13.5.sp,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'pack_no_past_sessions_subtitle'.tr(),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontFamily: MyString.rubikRegular,
              fontSize: 10.sp,
            ),
          ),
        ],
      ),
    );
  }
}
