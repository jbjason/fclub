import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/feature/common/presentation/widget/image_widgets/app_image.dart';
import 'package:fclub/feature/common/presentation/widget/image_widgets/app_image_source.dart';
import 'package:fclub/feature/common/presentation/widget/image_widgets/app_image_viewer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Compact clickable thumbnail for a transaction's attached receipt image.
/// Tapping opens [AppImageViewer] in full-screen zoomable mode.
class ClubPaymentImagePreview extends StatelessWidget {
  const ClubPaymentImagePreview({
    super.key,
    required this.imageUrl,
    this.title,
  });

  final String imageUrl;
  final String? title;

  void _openViewer(BuildContext context) {
    showAppImageViewer(
      context,
      images: [AppImageSource.network(imageUrl, title: title)],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final cleanUrl = imageUrl.trim();
    if (cleanUrl.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: EdgeInsets.all(7.w),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: .42),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: MyColor.primary.withValues(alpha: .16),
        ),
      ),
      child: Row(
        children: [
          AppImage.network(
            cleanUrl,
            title: title,
            width: 46.r,
            height: 46.r,
            borderRadius: BorderRadius.circular(9.r),
          ),
          SizedBox(width: 9.w),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(8.r),
              onTap: () => _openViewer(context),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 4.w),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'club_payment_image_label'.tr(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: MyString.poppinsMedium,
                              fontSize: 11.sp,
                              color: colors.onSurface,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            'attachments.zoom_in'.tr(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: MyString.rubikRegular,
                              fontSize: 9.5.sp,
                              color: MyColor.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.zoom_in_rounded,
                      size: 18.r,
                      color: MyColor.primary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
