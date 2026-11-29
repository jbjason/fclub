import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/feature/locker/presentation/provider/locker_provider.dart';
import 'package:fclub/feature/locker/presentation/widgets/locker_card_shell.dart';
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
          SizedBox(height: 14.h),
          LockerCardShell(
            accent: MyColor.secondary,
            borderRadius: BorderRadius.circular(20.r),
            padding: EdgeInsets.all(15.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'locker_setup_form_title'.tr(),
                  style: TextStyle(
                    fontFamily: MyString.poppinsBold,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'locker_setup_form_description'.tr(),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontFamily: MyString.rubikRegular,
                    fontSize: 10.sp,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 14.h),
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
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: provider.isSubmitting ? null : _create,
                    icon: provider.isSubmitting
                        ? CupertinoActivityIndicator(radius: 8.r)
                        : Icon(Icons.lock_open_rounded, size: 17.r),
                    label: Text('locker_open'.tr()),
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
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.appColors;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: colors.heroDecoration(borderRadius: BorderRadius.circular(22.r)),
      child: Row(
        children: [
          Container(
            width: 50.r,
            height: 50.r,
            decoration: BoxDecoration(
              color: colors.heroPillBackground,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: colors.heroPillBorder),
            ),
            child: Icon(
              Icons.lock_outline_rounded,
              color: colorScheme.primary,
              size: 24.r,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'locker_setup_hero_kicker'.tr(),
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontFamily: MyString.rubikMedium,
                    fontSize: 8.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  'locker_setup_hero_title'.tr(),
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontFamily: MyString.poppinsBold,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'locker_setup_hero_subtitle'.tr(),
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontFamily: MyString.rubikRegular,
                    fontSize: 9.sp,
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
