import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/feature/pack_check/presentation/widgets/shared/pack_gradient_banner.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PackNewSessionSheet extends StatefulWidget {
  const PackNewSessionSheet({super.key});

  static Future<String?> show(BuildContext context) =>
      showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Colors.transparent,
        barrierColor: Colors.black.withValues(alpha: 0.56),
        builder: (_) => const PackNewSessionSheet(),
      );

  @override
  State<PackNewSessionSheet> createState() => _PackNewSessionSheetState();
}

class _PackNewSessionSheetState extends State<PackNewSessionSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _controller.text.trim();
    Navigator.pop(
      context,
      value.isEmpty ? 'pack_default_trip_name'.tr() : value,
    );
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
                            Icons.explore_rounded,
                            color: Colors.white,
                            size: 20.r,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'pack_where_heading'.tr().toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: const Color(0xFFE5C46F),
                                  fontFamily: MyString.rubikMedium,
                                  fontSize: 8.sp,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.1,
                                ),
                              ),
                              Text(
                                'pack_new_session'.tr(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontFamily: MyString.poppinsBold,
                                  fontSize: 16.5.sp,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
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
                padding: EdgeInsets.fromLTRB(12.w, 16.h, 12.w, 20.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'pack_where_heading'.tr(),
                      style: TextStyle(
                        color: colors.onSurface,
                        fontFamily: MyString.poppinsBold,
                        fontSize: 12.5.sp,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    TextField(
                      controller: _controller,
                      autofocus: true,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _submit(),
                      style: TextStyle(
                        fontFamily: MyString.rubikMedium,
                        fontSize: 13.sp,
                      ),
                      decoration: InputDecoration(
                        hintText: 'pack_trip_name_hint'.tr(),
                        prefixIcon: const Icon(Icons.location_on_outlined),
                      ),
                    ),
                    SizedBox(height: 14.h),
                    Container(
                      width: double.infinity,
                      height: 46.h,
                      decoration: BoxDecoration(
                        gradient: themeColors.actionGradient,
                        borderRadius: BorderRadius.circular(14.r),
                        boxShadow: [
                          BoxShadow(
                            color: themeColors.primary.withValues(alpha: 0.22),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: FilledButton.icon(
                        onPressed: _submit,
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                        ),
                        icon: Icon(Icons.arrow_forward_rounded, size: 17.r),
                        label: Text(
                          'pack_create'.tr(),
                          style: TextStyle(
                            fontFamily: MyString.poppinsBold,
                            fontSize: 12.5.sp,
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
        ),
      ),
    );
  }
}
