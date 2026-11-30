import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/core/widgets/app_adaptive_action_sheet.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

enum TourManageMenuAction { editBudget, settlementSummary }

class TourManageAppBar extends StatelessWidget implements PreferredSizeWidget {
  const TourManageAppBar({
    super.key,
    required this.title,
    required this.canEdit,
    required this.onManageParticipants,
    required this.onEditBudget,
    required this.onOpenSummary,
    this.onAddRecord,
  });

  final String title;
  final bool canEdit;
  final VoidCallback onManageParticipants;
  final VoidCallback onEditBudget;
  final VoidCallback onOpenSummary;
  final VoidCallback? onAddRecord;

  Future<void> _showActions(BuildContext context) async {
    final action = await AppAdaptiveActionSheet.show<TourManageMenuAction>(
      context,
      cancelLabel: 'cancel'.tr(),
      actions: [
        if (canEdit)
          AppSheetAction(
            value: TourManageMenuAction.editBudget,
            label: 'tour_edit_budget'.tr(),
          ),
        AppSheetAction(
          value: TourManageMenuAction.settlementSummary,
          label: 'settlement_summary'.tr(),
        ),
      ],
    );
    if (!context.mounted) return;
    switch (action) {
      case TourManageMenuAction.editBudget:
        onEditBudget();
      case TourManageMenuAction.settlementSummary:
        onOpenSummary();
      case null:
        break;
    }
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AppBar(
      backgroundColor: colors.surface.withValues(alpha: .92),
      title: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(
            'tour_cloud_ledger'.tr(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: MyColor.primary,
              fontFamily: MyString.rubikMedium,
              fontSize: 8,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.4,
            ),
          ),
        ],
      ),
      actions: [
        if (onAddRecord != null)
          IconButton(
            tooltip: 'tour_add_record'.tr(),
            onPressed: onAddRecord,
            icon: const Icon(CupertinoIcons.add_circled),
          ),
        if (canEdit)
          IconButton.filledTonal(
            tooltip: 'manage_members'.tr(),
            onPressed: onManageParticipants,
            icon: const Icon(Icons.group_add_rounded),
          ),
        if (defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS)
          IconButton(
            tooltip: 'more'.tr(),
            onPressed: () => _showActions(context),
            icon: const Icon(CupertinoIcons.ellipsis),
          )
        else
          PopupMenuButton<TourManageMenuAction>(
            tooltip: MaterialLocalizations.of(context).showMenuTooltip,
            onSelected: (action) {
              switch (action) {
                case TourManageMenuAction.editBudget:
                  onEditBudget();
                  break;
                case TourManageMenuAction.settlementSummary:
                  onOpenSummary();
                  break;
              }
            },
            itemBuilder: (_) => [
              if (canEdit)
                PopupMenuItem(
                  value: TourManageMenuAction.editBudget,
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.tune_rounded),
                    title: Text('tour_edit_budget'.tr()),
                  ),
                ),
              PopupMenuItem(
                value: TourManageMenuAction.settlementSummary,
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.receipt_long_rounded),
                  title: Text('settlement_summary'.tr()),
                ),
              ),
            ],
          ),
        const SizedBox(width: 8),
      ],
    );
  }
}
