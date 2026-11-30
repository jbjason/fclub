import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

class TourHistoryAppBar extends StatelessWidget implements PreferredSizeWidget {
  const TourHistoryAppBar({
    super.key,
    required this.title,
    required this.onBack,
    this.onAdd,
  });
  final String title;
  final VoidCallback onBack;
  final VoidCallback? onAdd;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AppBar(
      backgroundColor: colors.surface.withValues(alpha: .92),
      leading: IconButton(
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        onPressed: onBack,
        icon: const Icon(Icons.arrow_back_ios_new_rounded),
      ),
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
        if (onAdd != null)
          IconButton(
            tooltip: 'tour_start'.tr(),
            onPressed: onAdd,
            icon: const Icon(CupertinoIcons.add_circled),
          ),
        const SizedBox(width: 8),
      ],
    );
  }
}
