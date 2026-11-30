import 'package:fclub/core/widgets/app_activity_indicator.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/util/my_dialog.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/feature/kurbani/presentation/provider/kurbani_provider.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/shared/kurbani_card_shell.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/shared/kurbani_state_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class KurbaniProjectSetupPanel extends StatefulWidget {
  const KurbaniProjectSetupPanel({super.key});

  @override
  State<KurbaniProjectSetupPanel> createState() =>
      _KurbaniProjectSetupPanelState();
}

class _KurbaniProjectSetupPanelState extends State<KurbaniProjectSetupPanel> {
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
      await context.read<KurbaniProvider>().createProject(
        name: _nameController.text,
      );
    } catch (_) {
      if (!mounted) return;
      final key = context.read<KurbaniProvider>().actionError;
      MyDialog().showFailedToast(
        context: context,
        msg: (key ?? 'kurbani_error_unknown').tr(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KurbaniProvider>();
    if (!provider.isGroupAdmin) {
      return KurbaniStatePanel(
        icon: Icons.admin_panel_settings_outlined,
        title: 'kurbani_create_unavailable'.tr(),
        message: 'kurbani_create_admin_only'.tr(),
      );
    }
    return Form(
      key: _formKey,
      child: ListView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 32.h),
        children: [
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: context.appColors.heroDecoration(
              borderRadius: BorderRadius.circular(24.r),
            ),
            child: Row(
              children: [
                Container(
                  width: 50.r,
                  height: 50.r,
                  decoration: BoxDecoration(
                    color: context.appColors.heroPillBackground,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: context.appColors.heroPillBorder),
                  ),
                  child: Icon(
                    Icons.nightlight_round,
                    color: Theme.of(context).colorScheme.primary,
                    size: 26.r,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'kurbani_setup_kicker'.tr(),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontFamily: MyString.rubikMedium,
                          fontSize: 8.5.sp,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        'kurbani_setup_title'.tr(),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontFamily: MyString.poppinsBold,
                          fontSize: 17.sp,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        'kurbani_setup_subtitle'.tr(),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontFamily: MyString.rubikRegular,
                          fontSize: 9.5.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 14.h),
          KurbaniCardShell(
            accent: MyColor.primary,
            borderRadius: BorderRadius.circular(20.r),
            padding: EdgeInsets.all(15.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'kurbani_project_details'.tr(),
                  style: TextStyle(
                    fontFamily: MyString.poppinsBold,
                    fontSize: 13.5.sp,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'kurbani_project_details_hint'.tr(),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontFamily: MyString.rubikRegular,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 17),
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'kurbani_project_name'.tr(),
                    prefixIcon: const Icon(Icons.mosque_rounded),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'kurbani_project_name_required'.tr()
                      : null,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: provider.isSubmitting ? null : _create,
                    icon: provider.isSubmitting
                        ? const SizedBox.square(
                            dimension: 18,
                            child: AppActivityIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.auto_awesome_rounded),
                    label: Text('kurbani_launch_project'.tr()),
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
