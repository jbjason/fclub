import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/util/my_dialog.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/feature/pack_check/presentation/widgets/shared/pack_gradient_banner.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../data/pack_item_icons.dart';
import '../provider/pack_check_provider.dart';

class PackAddItemDialog extends StatefulWidget {
  const PackAddItemDialog({super.key});

  static Future<void> show(BuildContext context) {
    final provider = context.read<PackCheckProvider>();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.56),
      builder: (_) => ChangeNotifierProvider.value(
        value: provider,
        child: const PackAddItemDialog(),
      ),
    );
  }

  @override
  State<PackAddItemDialog> createState() => _PackAddItemDialogState();
}

class _PackAddItemDialogState extends State<PackAddItemDialog> {
  final _nameController = TextEditingController();
  IconData _selectedIcon = Icons.star_rounded;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit({ImageSource? source}) async {
    final name = _nameController.text.trim();
    if (name.isEmpty && source == null) {
      MyDialog().showFailedToast(
        context: context,
        msg: 'pack_enter_name_error'.tr(),
      );
      return;
    }
    final provider = context.read<PackCheckProvider>();
    Navigator.pop(context);
    if (source == null) {
      await provider.addCustomItem(name: name, icon: _selectedIcon);
    } else {
      await provider.addPhotoItem(
        name: name.isEmpty ? 'pack_custom_fallback'.tr() : name,
        source: source,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final themeColors = context.appColors;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Material(
        color: colors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PackGradientBanner(
                gradient: PackGradientBanner.defaultHeroGradient(themeColors),
                borderRadius: 0,
                padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 14.h),
                child: Column(
                  children: [
                    Container(
                      width: 36.w,
                      height: 3.5.h,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    SizedBox(height: 11.h),
                    Row(
                      children: [
                        Container(
                          width: 40.r,
                          height: 40.r,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(13.r),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.22),
                            ),
                          ),
                          child: Icon(
                            Icons.add_photo_alternate_rounded,
                            color: Colors.white,
                            size: 20.r,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Text(
                            'pack_add_custom_item'.tr(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontFamily: MyString.poppinsBold,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        CupertinoButton(
                          padding: EdgeInsets.all(6.r),
                          minimumSize: Size(32.r, 32.r),
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10.r),
                          onPressed: () => Navigator.pop(context),
                          child: Icon(
                            Icons.close_rounded,
                            size: 17.r,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(12.w, 14.h, 12.w, 20.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _nameController,
                      autofocus: true,
                      textCapitalization: TextCapitalization.words,
                      style: TextStyle(
                        fontFamily: MyString.rubikMedium,
                        fontSize: 13.sp,
                      ),
                      decoration: InputDecoration(
                        hintText: 'pack_item_name_hint'.tr(),
                        prefixIcon: const Icon(Icons.label_outline_rounded),
                      ),
                    ),
                    SizedBox(height: 13.h),
                    Text(
                      'pack_choose_icon'.tr(),
                      style: TextStyle(
                        color: colors.onSurface,
                        fontFamily: MyString.poppinsBold,
                        fontSize: 11.5.sp,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    SizedBox(
                      height: 44.r,
                      child: ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        scrollDirection: Axis.horizontal,
                        itemCount: PackItemIcons.choices.length,
                        separatorBuilder: (_, index) => SizedBox(width: 7.w),
                        itemBuilder: (_, index) {
                          final icon = PackItemIcons.choices[index];
                          final selected = icon == _selectedIcon;
                          return InkWell(
                            onTap: () => setState(() => _selectedIcon = icon),
                            borderRadius: BorderRadius.circular(13.r),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              width: 44.r,
                              decoration: BoxDecoration(
                                gradient: selected
                                    ? themeColors.actionGradient
                                    : null,
                                color: selected
                                    ? null
                                    : colors.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(13.r),
                                border: Border.all(
                                  color: selected
                                      ? Colors.transparent
                                      : colors.outlineVariant.withValues(
                                          alpha: 0.5,
                                        ),
                                ),
                              ),
                              child: Icon(
                                icon,
                                size: 20.r,
                                color: selected
                                    ? Colors.white
                                    : colors.onSurfaceVariant,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(height: 15.h),
                    Row(
                      children: [
                        Expanded(
                          child: _ActionTile(
                            icon: Icons.add_circle_outline_rounded,
                            label: 'pack_add_icon_item'.tr(),
                            color: themeColors.primary,
                            onTap: _submit,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: _ActionTile(
                            icon: Icons.camera_alt_rounded,
                            label: 'pack_take_photo'.tr(),
                            color: themeColors.secondary,
                            onTap: () => _submit(source: ImageSource.camera),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: _ActionTile(
                            icon: Icons.photo_library_rounded,
                            label: 'pack_from_gallery'.tr(),
                            color: themeColors.success,
                            onTap: () => _submit(source: ImageSource.gallery),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14.r);
    return Material(
      color: color.withValues(alpha: 0.11),
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 10.h),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: color.withValues(alpha: 0.28)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 19.r),
              SizedBox(height: 4.h),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontFamily: MyString.rubikMedium,
                  fontSize: 8.5.sp,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
