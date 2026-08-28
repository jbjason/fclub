import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/feature/home/data/models/user_group.dart';
import 'package:fclub/feature/home/presentation/widgets/group_gateway_widgets/group_gateway_actions.dart';
import 'package:fclub/feature/home/presentation/widgets/group_gateway_widgets/group_gateway_header.dart';
import 'package:fclub/feature/home/presentation/widgets/group_gateway_widgets/group_gateway_hero.dart';
import 'package:fclub/feature/home/presentation/widgets/group_gateway_widgets/group_gateway_section_label.dart';
import 'package:fclub/feature/home/presentation/widgets/group_gateway_widgets/group_privacy_note.dart';
import 'package:fclub/feature/home/presentation/widgets/group_gateway_widgets/user_groups_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class GroupGatewayContent extends StatefulWidget {
  const GroupGatewayContent({
    super.key,
    required this.pinController,
    required this.pinFocusNode,
    required this.isJoining,
    required this.onPinChanged,
    required this.onJoin,
    required this.onCreate,
    required this.showUserGroups,
    required this.groups,
    required this.isLoadingGroups,
    required this.hasGroupsError,
    required this.selectingGroupId,
    required this.onSelectGroup,
    required this.onRetryGroups,
    required this.isSigningOut,
    required this.onSignOut,
  });

  final TextEditingController pinController;
  final FocusNode pinFocusNode;
  final bool isJoining;
  final ValueChanged<String> onPinChanged;
  final VoidCallback onJoin;
  final VoidCallback onCreate;
  final bool showUserGroups;
  final List<UserGroup> groups;
  final bool isLoadingGroups;
  final bool hasGroupsError;
  final String? selectingGroupId;
  final ValueChanged<UserGroup> onSelectGroup;
  final VoidCallback onRetryGroups;
  final bool isSigningOut;
  final VoidCallback onSignOut;

  @override
  State<GroupGatewayContent> createState() => _GroupGatewayContentState();
}

class _GroupGatewayContentState extends State<GroupGatewayContent> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = MediaQuery.sizeOf(context).height < 760;
        final maxContentWidth = constraints.maxWidth >= 920 ? 900.0 : 720.0;
        final horizontalPadding = constraints.maxWidth < 360 ? 14.w : 20.w;
        final majorGap = compact ? 13.h : 20.h;

        return Scrollbar(
          controller: _scrollController,
          thumbVisibility: true,
          thickness: 3,
          radius: const Radius.circular(8),
          child: SingleChildScrollView(
            controller: _scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              compact ? 10.h : 14.h,
              horizontalPadding + 4.w,
              compact ? 18.h : 24.h,
            ),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxContentWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GroupGatewayHeader(
                      isSigningOut: widget.isSigningOut,
                      onSignOut: widget.onSignOut,
                    ),
                    SizedBox(height: majorGap),
                    const GroupGatewayHero(),
                    if (widget.showUserGroups) ...[
                      SizedBox(height: majorGap),
                      UserGroupsSection(
                        groups: widget.groups,
                        isLoading: widget.isLoadingGroups,
                        hasError: widget.hasGroupsError,
                        selectingGroupId: widget.selectingGroupId,
                        onSelect: widget.onSelectGroup,
                        onRetry: widget.onRetryGroups,
                      ),
                    ],
                    SizedBox(height: majorGap),
                    GroupGatewaySectionLabel(
                      label: 'group_gateway_choose_path'.tr(),
                    ),
                    SizedBox(height: compact ? 8.h : 10.h),
                    GroupGatewayActions(
                      controller: widget.pinController,
                      focusNode: widget.pinFocusNode,
                      isJoining: widget.isJoining,
                      onPinChanged: widget.onPinChanged,
                      onJoin: widget.onJoin,
                      onCreate: widget.onCreate,
                    ),
                    SizedBox(height: compact ? 13.h : 18.h),
                    const GroupPrivacyNote(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
