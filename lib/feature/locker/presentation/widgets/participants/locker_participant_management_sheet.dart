import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/feature/locker/data/models/locker_participant.dart';
import 'package:fclub/feature/locker/presentation/provider/locker_provider.dart';
import 'package:fclub/feature/locker/presentation/widgets/locker_card_shell.dart';
import 'package:fclub/feature/locker/presentation/widgets/participants/locker_participant_tile.dart';
import 'package:fclub/feature/locker/presentation/widgets/shared/locker_orbit_artwork.dart';
import 'package:fclub/feature/locker/presentation/widgets/shared/locker_section_title.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class LockerParticipantManagementSheet extends StatefulWidget {
  const LockerParticipantManagementSheet({super.key});

  @override
  State<LockerParticipantManagementSheet> createState() =>
      _LockerParticipantManagementSheetState();
}

class _LockerParticipantManagementSheetState
    extends State<LockerParticipantManagementSheet> {
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<LockerProvider>().loadAvailableParticipants();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LockerProvider>();
    final colors = Theme.of(context).colorScheme;
    final themeColors = context.appColors;
    final normalizedQuery = _query.trim().toLowerCase();
    final candidates = provider.availableParticipants
        .where(
          (participant) =>
              normalizedQuery.isEmpty ||
              participant.username.toLowerCase().contains(normalizedQuery) ||
              participant.email.toLowerCase().contains(normalizedQuery),
        )
        .toList(growable: false);

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.56,
      maxChildSize: 0.96,
      expand: false,
      snap: true,
      snapSizes: const [0.56, 0.9],
      builder: (context, scrollController) => Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
          boxShadow: [
            BoxShadow(
              color: colors.shadow.withValues(
                alpha: themeColors.isDark ? 0.42 : 0.14,
              ),
              blurRadius: 28,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: Column(
          children: [
            SizedBox(height: 10.h),
            Container(
              width: 38.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: colors.outlineVariant,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            _SheetHeader(
              participantCount: provider.participants.length,
              onClose: () => Navigator.pop(context),
            ),
            Divider(
              height: 1,
              color: colors.outlineVariant.withValues(alpha: 0.55),
            ),
            Expanded(
              child: ListView(
                controller: scrollController,
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(12.w, 16.h, 12.w, 32.h),
                children: [
                  _SectionHeader(
                    label: 'locker_current_participants'.tr(),
                    count: provider.participants.length,
                    accent: themeColors.isDark
                        ? themeColors.secondary
                        : themeColors.primary,
                  ),
                  SizedBox(height: 10.h),
                  ...provider.participants.map(
                    (participant) => LockerParticipantTile(
                      participant: participant,
                      isAdmin: participant.id == provider.project?.adminId,
                      canManage: !provider.isSubmitting,
                      canTransferAdmin: provider.isProjectAdmin,
                      onRemove: () => _confirmRemove(context, participant),
                      onTransferAdmin: () =>
                          _confirmTransfer(context, participant),
                    ),
                  ),
                  SizedBox(height: 18.h),
                  _SectionHeader(
                    label: 'locker_add_from_group'.tr(),
                    count: provider.availableParticipants.length,
                    accent: themeColors.tertiary,
                  ),
                  SizedBox(height: 10.h),
                  TextField(
                    onChanged: (value) => setState(() => _query = value),
                    decoration: InputDecoration(
                      hintText: 'locker_search_name_email'.tr(),
                      prefixIcon: const Icon(Icons.search_rounded),
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (provider.isLoadingParticipants)
                    Padding(
                      padding: EdgeInsets.all(30.h),
                      child: Center(
                        child: CupertinoActivityIndicator(radius: 12.r),
                      ),
                    )
                  else if (provider.actionError != null)
                    _LoadError(
                      message: provider.actionError!,
                      onRetry: provider.loadAvailableParticipants,
                    )
                  else if (candidates.isEmpty)
                    _EmptyCandidates(hasQuery: normalizedQuery.isNotEmpty)
                  else
                    ...candidates.map(
                      (candidate) => _CandidateTile(
                        participant: candidate,
                        isSubmitting: provider.isSubmitting,
                        onAdd: () => _add(context, candidate),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _add(BuildContext context, LockerParticipant participant) async {
    await _run(
      context,
      () => context.read<LockerProvider>().addParticipant(participant.id),
    );
  }

  Future<void> _confirmRemove(
    BuildContext context,
    LockerParticipant participant,
  ) async {
    final themeColors = context.appColors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          Icons.person_remove_alt_1_rounded,
          color: themeColors.danger,
        ),
        title: Text(
          'locker_remove_title'.tr(namedArgs: {'name': participant.username}),
        ),
        content: Text('locker_remove_message'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('cancel'.tr()),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: themeColors.danger),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text('locker_remove_participant'.tr()),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await _run(
      context,
      () => context.read<LockerProvider>().removeParticipant(participant.id),
    );
  }

  Future<void> _confirmTransfer(
    BuildContext context,
    LockerParticipant participant,
  ) async {
    final colorScheme = Theme.of(context).colorScheme;
    final themeColors = context.appColors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          Icons.admin_panel_settings_rounded,
          color: themeColors.secondary,
        ),
        title: Text(
          'locker_transfer_title'.tr(namedArgs: {'name': participant.username}),
        ),
        content: Text(
          'locker_transfer_message'.tr(
            namedArgs: {'name': participant.username},
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('cancel'.tr()),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: themeColors.secondary,
              foregroundColor: colorScheme.onSecondary,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            icon: const Icon(Icons.swap_horiz_rounded),
            label: Text('locker_transfer_confirm'.tr()),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<LockerProvider>().transferAdmin(participant.id);
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'locker_transfer_success'.tr(
              namedArgs: {'name': participant.username},
            ),
          ),
        ),
      );
      Navigator.pop(context);
    } catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }

  void _showError(BuildContext context, Object error) {
    final message = context.read<LockerProvider>().actionError ?? '$error';
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _SheetHeader extends StatelessWidget {
  const _SheetHeader({required this.participantCount, required this.onClose});

  final int participantCount;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final themeColors = context.appColors;

    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 12.h),
      child: Row(
        children: [
          Container(
            width: 44.r,
            height: 44.r,
            decoration: BoxDecoration(
              gradient: themeColors.actionGradient,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: const Icon(Icons.group_work_rounded, color: Colors.white),
          ),
          SizedBox(width: 11.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'locker_manage_participants'.tr(),
                  style: TextStyle(
                    color: colors.onSurface,
                    fontFamily: MyString.poppinsBold,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'locker_manage_participants_subtitle'.tr(
                    namedArgs: {'count': participantCount.toString()},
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
          CupertinoButton(
            padding: EdgeInsets.all(6.r),
            minimumSize: Size(34.r, 34.r),
            color: colors.surfaceContainerHighest.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(12.r),
            onPressed: onClose,
            child: Icon(
              Icons.close_rounded,
              size: 18.r,
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.label,
    required this.count,
    required this.accent,
  });

  final String label;
  final int count;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return LockerSectionTitle(
      title: label,
      accentPair: [accent, Theme.of(context).colorScheme.primary],
      trailing: Container(
        padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 3.5.h),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          '$count',
          style: TextStyle(
            color: accent,
            fontFamily: MyString.poppinsBold,
            fontSize: 8.5.sp,
          ),
        ),
      ),
    );
  }
}

class _CandidateTile extends StatelessWidget {
  const _CandidateTile({
    required this.participant,
    required this.isSubmitting,
    required this.onAdd,
  });

  final LockerParticipant participant;
  final bool isSubmitting;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final themeColors = context.appColors;

    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: LockerCardShell(
        accent: themeColors.primary,
        borderRadius: BorderRadius.circular(17.r),
        padding: EdgeInsets.fromLTRB(11.w, 10.h, 10.w, 10.h),
        child: Row(
          children: [
            LockerParticipantAvatar(participant: participant),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    participant.username,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.onSurface,
                      fontFamily: MyString.poppinsMedium,
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    participant.email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontFamily: MyString.rubikRegular,
                      fontSize: 9.sp,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Container(
              decoration: BoxDecoration(
                gradient: isSubmitting ? null : themeColors.actionGradient,
                color: isSubmitting ? colors.surfaceContainerHighest : null,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: CupertinoButton(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                minimumSize: Size(0, 32.h),
                borderRadius: BorderRadius.circular(20.r),
                onPressed: isSubmitting ? null : onAdd,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.person_add_alt_1_rounded,
                      size: 14.r,
                      color: Colors.white,
                    ),
                    SizedBox(width: 5.w),
                    Text(
                      'locker_add_member'.tr(),
                      style: TextStyle(
                        color: Colors.white,
                        fontFamily: MyString.poppinsMedium,
                        fontSize: 10.5.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCandidates extends StatelessWidget {
  const _EmptyCandidates({required this.hasQuery});

  final bool hasQuery;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final themeColors = context.appColors;
    final accent = themeColors.isDark
        ? themeColors.secondary
        : themeColors.primary;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 22.h),
      child: Column(
        children: [
          LockerOrbitArtwork(
            icon: hasQuery ? Icons.search_off_rounded : Icons.group_rounded,
            accent: accent,
            size: 68,
          ),
          SizedBox(height: 10.h),
          Text(
            (hasQuery ? 'locker_no_matching_members' : 'locker_everyone_added')
                .tr(),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontFamily: MyString.rubikRegular,
              fontSize: 10.5.sp,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final themeColors = context.appColors;

    return Container(
      margin: EdgeInsets.symmetric(vertical: 14.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: themeColors.danger.withValues(
          alpha: themeColors.isDark ? 0.14 : 0.08,
        ),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: themeColors.danger.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: themeColors.danger,
              fontFamily: MyString.rubikRegular,
              fontSize: 10.5.sp,
            ),
          ),
          SizedBox(height: 10.h),
          CupertinoButton(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
            minimumSize: Size(0, 32.h),
            color: themeColors.danger.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(18.r),
            onPressed: onRetry,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  CupertinoIcons.refresh,
                  size: 14.r,
                  color: themeColors.danger,
                ),
                SizedBox(width: 5.w),
                Text(
                  'group_retry'.tr(),
                  style: TextStyle(
                    color: themeColors.danger,
                    fontFamily: MyString.poppinsMedium,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
