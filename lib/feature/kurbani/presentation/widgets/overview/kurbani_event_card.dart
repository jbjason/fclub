import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/feature/kurbani/data/models/kurbani_event.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/shared/kurbani_card_shell.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/shared/kurbani_status_badge.dart';
import 'package:fclub/core/widgets/app_adaptive_action_sheet.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class KurbaniEventCard extends StatelessWidget {
  const KurbaniEventCard({
    super.key,
    required this.event,
    required this.onOpen,
    required this.canManage,
    this.onComplete,
    this.onDelete,
  });

  final KurbaniEvent event;
  final VoidCallback onOpen;
  final bool canManage;
  final VoidCallback? onComplete;
  final VoidCallback? onDelete;

  Future<void> _showActions(BuildContext context) async {
    final action = await AppAdaptiveActionSheet.show<String>(
      context,
      cancelLabel: 'cancel'.tr(),
      actions: [
        if (event.isActive)
          AppSheetAction(value: 'complete', label: 'kurbani_finish'.tr()),
        AppSheetAction(
          value: 'delete',
          label: 'delete'.tr(),
          destructive: true,
        ),
      ],
    );
    if (action == 'complete') onComplete?.call();
    if (action == 'delete') onDelete?.call();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accent = event.isActive ? MyColor.success : MyColor.primary;
    final locale = context.locale.toString();
    return KurbaniCardShell(
      accent: accent,
      onTap: onOpen,
      borderRadius: BorderRadius.circular(18.r),
      padding: EdgeInsets.all(12.w),
      child: Row(
        children: [
          Container(
            width: 42.r,
            height: 42.r,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [accent, MyColor.secondary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(13.r),
            ),
            child: Icon(
              event.isActive
                  ? Icons.auto_awesome_rounded
                  : Icons.history_rounded,
              color: Colors.white,
              size: 20.r,
            ),
          ),
          SizedBox(width: 11.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        event.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: MyString.poppinsBold,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(width: 6.w),
                    KurbaniStatusBadge(status: event.status),
                  ],
                ),
                SizedBox(height: 4.h),
                Text(
                  'kurbani_event_created'.tr(
                    namedArgs: {
                      'date': DateFormat.yMMMd(locale).format(event.createdAt),
                    },
                  ),
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontFamily: MyString.rubikRegular,
                    fontSize: 9.5.sp,
                  ),
                ),
              ],
            ),
          ),
          if (canManage)
            if (defaultTargetPlatform == TargetPlatform.iOS ||
                defaultTargetPlatform == TargetPlatform.macOS)
              IconButton(
                tooltip: 'more'.tr(),
                onPressed: () => _showActions(context),
                icon: const Icon(CupertinoIcons.ellipsis),
              )
            else
              PopupMenuButton<String>(
                tooltip: 'kurbani_event_actions'.tr(),
                onSelected: (value) {
                  if (value == 'complete') onComplete?.call();
                  if (value == 'delete') onDelete?.call();
                },
                itemBuilder: (_) => [
                  if (event.isActive)
                    PopupMenuItem(
                      value: 'complete',
                      child: Text('kurbani_finish'.tr()),
                    ),
                  PopupMenuItem(value: 'delete', child: Text('delete'.tr())),
                ],
              )
          else
            Icon(
              Icons.chevron_right_rounded,
              color: colors.outline,
              size: 20.r,
            ),
        ],
      ),
    );
  }
}
