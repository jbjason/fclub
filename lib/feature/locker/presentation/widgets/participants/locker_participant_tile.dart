import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/feature/locker/data/models/locker_participant.dart';
import 'package:fclub/feature/locker/presentation/widgets/locker_card_shell.dart';
import 'package:flutter/material.dart';
import 'package:fclub/core/widgets/app_adaptive_action_sheet.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LockerParticipantTile extends StatelessWidget {
  const LockerParticipantTile({
    super.key,
    required this.participant,
    required this.isAdmin,
    required this.canManage,
    required this.canTransferAdmin,
    required this.onRemove,
    required this.onTransferAdmin,
  });

  final LockerParticipant participant;
  final bool isAdmin;
  final bool canManage;
  final bool canTransferAdmin;
  final VoidCallback onRemove;
  final VoidCallback onTransferAdmin;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final themeColors = context.appColors;
    final accent = isAdmin ? themeColors.secondary : themeColors.primary;

    return Padding(
      padding: EdgeInsets.only(bottom: 7.h),
      child: LockerCardShell(
        accent: accent,
        borderRadius: BorderRadius.circular(15.r),
        padding: EdgeInsets.fromLTRB(10.w, 7.h, 5.w, 7.h),
        child: Row(
          children: [
            LockerParticipantAvatar(participant: participant, size: 36),
            SizedBox(width: 9.w),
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
                      fontSize: 8.5.sp,
                    ),
                  ),
                ],
              ),
            ),
            if (isAdmin)
              Container(
                margin: EdgeInsets.only(right: 4.w),
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.5.h),
                decoration: BoxDecoration(
                  color: accent.withValues(
                    alpha: themeColors.isDark ? 0.16 : 0.10,
                  ),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: accent.withValues(alpha: 0.25)),
                ),
                child: Text(
                  'locker_admin_badge'.tr(),
                  style: TextStyle(
                    color: accent,
                    fontFamily: MyString.poppinsBold,
                    fontSize: 7.2.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
              )
            else if (defaultTargetPlatform == TargetPlatform.iOS ||
                defaultTargetPlatform == TargetPlatform.macOS)
              IconButton(
                tooltip: 'locker_participant_actions'.tr(),
                onPressed: canManage
                    ? () async {
                        final action =
                            await AppAdaptiveActionSheet.show<
                              _ParticipantAction
                            >(
                              context,
                              cancelLabel: 'cancel'.tr(),
                              actions: [
                                if (canTransferAdmin)
                                  AppSheetAction(
                                    value: _ParticipantAction.transfer,
                                    label: 'locker_make_project_admin'.tr(),
                                  ),
                                AppSheetAction(
                                  value: _ParticipantAction.remove,
                                  label: 'locker_remove_participant'.tr(),
                                  destructive: true,
                                ),
                              ],
                            );
                        if (action == _ParticipantAction.transfer) {
                          onTransferAdmin();
                        }
                        if (action == _ParticipantAction.remove) {
                          onRemove();
                        }
                      }
                    : null,
                icon: const Icon(CupertinoIcons.ellipsis),
              )
            else
              PopupMenuButton<_ParticipantAction>(
                enabled: canManage,
                tooltip: 'locker_participant_actions'.tr(),
                icon: Icon(Icons.more_horiz_rounded, size: 19.r),
                onSelected: (action) {
                  switch (action) {
                    case _ParticipantAction.transfer:
                      onTransferAdmin();
                    case _ParticipantAction.remove:
                      onRemove();
                  }
                },
                itemBuilder: (context) => [
                  if (canTransferAdmin)
                    PopupMenuItem(
                      value: _ParticipantAction.transfer,
                      child: Row(
                        children: [
                          Icon(
                            Icons.admin_panel_settings_rounded,
                            color: themeColors.secondary,
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: Text('locker_make_project_admin'.tr()),
                          ),
                        ],
                      ),
                    ),
                  PopupMenuItem(
                    value: _ParticipantAction.remove,
                    child: Row(
                      children: [
                        Icon(
                          Icons.person_remove_alt_1_rounded,
                          color: themeColors.danger,
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Text(
                            'locker_remove_participant'.tr(),
                            style: TextStyle(color: themeColors.danger),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class LockerParticipantAvatar extends StatelessWidget {
  const LockerParticipantAvatar({
    super.key,
    required this.participant,
    this.size = 38,
  });

  final LockerParticipant participant;
  final double size;

  @override
  Widget build(BuildContext context) {
    const gradients = AppThemeColors.avatarGradients;
    final gradient =
        gradients[participant.id.hashCode.abs() % gradients.length];
    final initial = participant.username.trim().isEmpty
        ? '?'
        : participant.username.trim().characters.first.toUpperCase();

    return Container(
      width: size.r,
      height: size.r,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: Theme.of(context).colorScheme.surfaceContainerLowest,
          width: 1.5,
        ),
      ),
      child: participant.profilePic.isNotEmpty
          ? Image.network(
              participant.profilePic,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _AvatarInitial(initial: initial),
            )
          : _AvatarInitial(initial: initial),
    );
  }
}

class _AvatarInitial extends StatelessWidget {
  const _AvatarInitial({required this.initial});

  final String initial;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        initial,
        style: TextStyle(
          color: Colors.white,
          fontFamily: MyString.poppinsBold,
          fontSize: 11.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

enum _ParticipantAction { transfer, remove }
