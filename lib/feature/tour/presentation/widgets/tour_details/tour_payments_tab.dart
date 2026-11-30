import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/widgets/app_pagination_footer.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/core/util/currency_formatter.dart';
import 'package:fclub/core/util/list_extensions.dart';
import 'package:fclub/feature/tour/data/models/tour_extra_payment.dart';
import 'package:fclub/feature/tour/data/models/tour_participant.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_card_shell.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_empty_state.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_member_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TourPaymentsTab extends StatefulWidget {
  const TourPaymentsTab({
    super.key,
    required this.payments,
    required this.members,
    this.onDelete,
  });

  final List<TourExtraPayment> payments;
  final List<TourParticipant> members;
  final void Function(String paymentId)? onDelete;

  @override
  State<TourPaymentsTab> createState() => _TourPaymentsTabState();
}

class _TourPaymentsTabState extends State<TourPaymentsTab> {
  static const _pageSize = 12;
  int _visibleCount = _pageSize;

  void _loadMore() {
    if (_visibleCount >= widget.payments.length) return;
    setState(() {
      _visibleCount = math.min(
        _visibleCount + _pageSize,
        widget.payments.length,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.payments.isEmpty) {
      return TourEmptyState(
        icon: Icons.payments_rounded,
        message: 'tour_no_payments'.tr(),
      );
    }

    final colorScheme = Theme.of(context).colorScheme;

    final shownCount = math.min(_visibleCount, widget.payments.length);
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.depth == 0 &&
            notification.metrics.extentAfter <= 32 &&
            _visibleCount < widget.payments.length) {
          _loadMore();
        }
        return false;
      },
      child: Scrollbar(
        child: ListView.builder(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
          itemCount: shownCount + 1,
          itemBuilder: (context, index) {
            if (index == shownCount) {
              return AppPaginationFooter(
                buttonKey: const ValueKey('tour-payments-load-more'),
                shownCount: shownCount,
                totalCount: widget.payments.length,
                onLoadMore: _loadMore,
              );
            }
            final payment = widget.payments[index];
            final member = widget.members.firstWhereOrNull(
              (m) => m.id == payment.memberId,
            );
            return TourCardShell(
              accent: MyColor.success,
              margin: EdgeInsets.only(bottom: 10.h),
              borderRadius: BorderRadius.circular(14.r),
              child: Row(
                children: [
                  TourMemberAvatar(
                    name: member?.name ?? 'Unknown',
                    colorIndex: member?.avatarColorIndex ?? 0,
                    radius: 18.r,
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          member?.name ?? 'Unknown',
                          style: TextStyle(
                            fontFamily: MyString.poppinsMedium,
                            fontWeight: FontWeight.w600,
                            fontSize: 14.sp,
                          ),
                        ),
                        if (payment.note != null && payment.note!.isNotEmpty)
                          Text(
                            payment.note!,
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: MyColor.success.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Text(
                      '+${CurrencyFormatter.format(payment.amount)}',
                      style: TextStyle(
                        fontFamily: MyString.poppinsBold,
                        fontWeight: FontWeight.w700,
                        fontSize: 12.sp,
                        color: MyColor.success,
                      ),
                    ),
                  ),
                  if (widget.onDelete != null)
                    IconButton(
                      tooltip: 'delete'.tr(),
                      onPressed: () => widget.onDelete!(payment.id),
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: colorScheme.error,
                        size: 19.r,
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
