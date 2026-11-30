import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/feature/pack_check/data/model/pack_item.dart';
import 'package:fclub/feature/pack_check/data/model/pack_session.dart';
import 'package:fclub/feature/pack_check/data/pack_item_icons.dart';
import 'package:fclub/feature/pack_check/presentation/widgets/shared/pack_card_shell.dart';
import 'package:fclub/feature/pack_check/presentation/widgets/shared/pack_gradient_banner.dart';
import 'package:fclub/feature/pack_check/presentation/widgets/shared/pack_orbit_artwork.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PackSessionDetailSheet extends StatelessWidget {
  const PackSessionDetailSheet({super.key, required this.session});

  final PackSession session;

  static Future<void> show(BuildContext context, PackSession session) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Colors.transparent,
        barrierColor: Colors.black.withValues(alpha: 0.56),
        builder: (_) => PackSessionDetailSheet(session: session),
      );

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final themeColors = context.appColors;
    final packed = session.items.where((item) => item.isPacked).toList();
    final date = DateFormat('d MMM y  •  h:mm a').format(session.createdAt);

    return FractionallySizedBox(
      heightFactor: 0.86,
      child: Material(
        color: colors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        clipBehavior: Clip.antiAlias,
        child: Column(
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
                          Icons.inventory_2_rounded,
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
                              'pack_packed_items'.tr().toUpperCase(),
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
                              session.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontFamily: MyString.poppinsBold,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              date,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.76),
                                fontFamily: MyString.rubikRegular,
                                fontSize: 9.sp,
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
            Expanded(
              child: packed.isEmpty
                  ? Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            PackOrbitArtwork(
                              icon: Icons.inventory_2_outlined,
                              accent: themeColors.isDark
                                  ? themeColors.secondary
                                  : themeColors.primary,
                              size: 56,
                            ),
                            SizedBox(height: 10.h),
                            Text(
                              'pack_no_items_packed'.tr(),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: colors.onSurfaceVariant,
                                fontFamily: MyString.rubikRegular,
                                fontSize: 11.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : GridView.builder(
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 12.h,
                      ),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8.w,
                        mainAxisSpacing: 8.h,
                        childAspectRatio: 0.94,
                      ),
                      itemCount: packed.length,
                      itemBuilder: (_, index) =>
                          _DetailItem(item: packed[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  const _DetailItem({required this.item});

  final PackItem item;

  @override
  Widget build(BuildContext context) {
    final themeColors = context.appColors;
    final accent = themeColors.isDark
        ? themeColors.secondary
        : themeColors.primary;

    return PackCardShell(
      accent: accent,
      borderRadius: BorderRadius.circular(15.r),
      padding: EdgeInsets.all(8.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (item.imagePath != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(9.r),
              child: Image.file(
                File(item.imagePath!),
                width: 34.r,
                height: 34.r,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Icon(
                  Icons.broken_image_outlined,
                  color: accent,
                  size: 26.r,
                ),
              ),
            )
          else
            Icon(
              PackItemIcons.resolve(item.iconCodePoint),
              color: accent,
              size: 26.r,
            ),
          SizedBox(height: 6.h),
          Text(
            item.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontFamily: MyString.rubikMedium,
              fontSize: 9.5.sp,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
