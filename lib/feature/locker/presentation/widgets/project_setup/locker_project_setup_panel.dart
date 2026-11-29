import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/feature/locker/presentation/provider/locker_provider.dart';
import 'package:fclub/feature/locker/presentation/widgets/locker_card_shell.dart';
import 'package:fclub/feature/locker/presentation/widgets/shared/locker_gradient_banner.dart';
import 'package:fclub/feature/locker/presentation/widgets/shared/locker_orbit_artwork.dart';
import 'package:fclub/feature/locker/presentation/widgets/shared/locker_section_title.dart';
import 'package:fclub/feature/locker/presentation/widgets/shared/locker_state_panel.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class LockerProjectSetupPanel extends StatefulWidget {
  const LockerProjectSetupPanel({super.key});

  @override
  State<LockerProjectSetupPanel> createState() =>
      _LockerProjectSetupPanelState();
}

class _LockerProjectSetupPanelState extends State<LockerProjectSetupPanel> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    try {
      await context.read<LockerProvider>().createProject(
        name: _nameController.text,
      );
    } catch (error) {
      if (!mounted) return;
      final message = context.read<LockerProvider>().actionError ?? '$error';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LockerProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final themeColors = context.appColors;

    if (!provider.isGroupAdmin) {
      return LockerStatePanel(
        icon: Icons.lock_outline_rounded,
        title: 'locker_create_unavailable'.tr(),
        message: 'locker_create_admin_only'.tr(),
      );
    }
    return Form(
      key: _formKey,
      child: ListView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 28.h),
        children: [
          const _LockerSetupHero(),
          SizedBox(height: 16.h),
          LockerCardShell(
            accent: themeColors.primary,
            borderRadius: BorderRadius.circular(22.r),
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LockerSectionTitle(title: 'locker_setup_form_title'.tr()),
                SizedBox(height: 6.h),
                Text(
                  'locker_setup_form_description'.tr(),
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontFamily: MyString.rubikRegular,
                    fontSize: 10.5.sp,
                    height: 1.45,
                  ),
                ),
                SizedBox(height: 15.h),
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'locker_project_name'.tr(),
                    prefixIcon: const Icon(
                      Icons.account_balance_wallet_rounded,
                    ),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'locker_project_name_required'.tr()
                      : null,
                ),
                SizedBox(height: 16.h),
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: provider.isSubmitting
                        ? null
                        : themeColors.actionGradient,
                    color: provider.isSubmitting
                        ? colorScheme.surfaceContainerHighest
                        : null,
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: provider.isSubmitting
                        ? null
                        : [
                            BoxShadow(
                              color: themeColors.primary.withValues(alpha: 0.24),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                  ),
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                    ),
                    onPressed: provider.isSubmitting ? null : _create,
                    icon: provider.isSubmitting
                        ? CupertinoActivityIndicator(
                            radius: 8.r,
                            color: Colors.white,
                          )
                        : Icon(Icons.lock_open_rounded, size: 17.r),
                    label: Text(
                      'locker_open'.tr(),
                      style: TextStyle(
                        fontFamily: MyString.poppinsMedium,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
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

class _LockerSetupHero extends StatelessWidget {
  const _LockerSetupHero();

  @override
  Widget build(BuildContext context) {
    return LockerGradientBanner(
      borderRadius: 24.r,
      padding: EdgeInsets.all(18.w),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'locker_setup_hero_kicker'.tr().toUpperCase(),
                  style: TextStyle(
                    color: const Color(0xFFE5C46F),
                    fontFamily: MyString.rubikMedium,
                    fontSize: 8.5.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
                SizedBox(height: 5.h),
                Text(
                  'locker_setup_hero_title'.tr(),
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: MyString.poppinsBold,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w800,
                    height: 1.12,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  'locker_setup_hero_subtitle'.tr(),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.78),
                    fontFamily: MyString.rubikRegular,
                    fontSize: 10.sp,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          LockerOrbitArtwork(
            icon: Icons.lock_outline_rounded,
            accent: Colors.white,
            size: 76,
            onDarkBanner: true,
          ),
        ],
      ),
    );
  }
}
