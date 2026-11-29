import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/core/util/my_dialog.dart';
import 'package:fclub/feature/tour/data/models/tour_expense.dart';
import 'package:fclub/feature/tour/presentation/provider/tour_event_provider.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_category_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

Future<void> showAddPersonalExpenseSheet(BuildContext context) {
  final provider = context.read<TourEventProvider>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => ChangeNotifierProvider.value(
      value: provider,
      child: const TourAddPersonalExpenseSheet(),
    ),
  );
}

class TourAddPersonalExpenseSheet extends StatefulWidget {
  const TourAddPersonalExpenseSheet({super.key});

  @override
  State<TourAddPersonalExpenseSheet> createState() =>
      _TourAddPersonalExpenseSheetState();
}

class _TourAddPersonalExpenseSheetState
    extends State<TourAddPersonalExpenseSheet> {
  final _title = TextEditingController();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  TourExpenseCategory _category = TourExpenseCategory.misc;
  bool _submitting = false;

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amount.text.trim());
    if (_title.text.trim().isEmpty ||
        amount == null ||
        !amount.isFinite ||
        amount <= 0) {
      MyDialog().showFailedToast(
        msg: 'tour_error_expense_fields'.tr(),
        context: context,
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      await context.read<TourEventProvider>().addPersonalExpense(
        title: _title.text.trim(),
        amount: amount,
        category: _category,
        note: _note.text.trim().isEmpty ? null : _note.text.trim(),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _submitting = false);
      final key = context.read<TourEventProvider>().actionError;
      MyDialog().showFailedToast(
        msg: (key ?? 'tour_error_unknown').tr(),
        context: context,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .86,
        ),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        ),
        padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 24.h),
        child: Scrollbar(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: colors.outlineVariant,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ),
                SizedBox(height: 22.h),
                Row(
                  children: [
                    Icon(
                      Icons.shopping_bag_rounded,
                      color: MyColor.primary,
                      size: 28.r,
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Text(
                        'tour_personal_purchase'.tr(),
                        style: TextStyle(
                          fontFamily: MyString.poppinsBold,
                          fontWeight: FontWeight.w700,
                          fontSize: 19.sp,
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'close'.tr(),
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                Text(
                  'tour_personal_form_hint'.tr(),
                  style: TextStyle(
                    fontFamily: MyString.poppinsRegular,
                    fontSize: 12.sp,
                    color: colors.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: 22.h),
                TextField(
                  controller: _title,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: 'tour_purchase_title'.tr(),
                  ),
                ),
                SizedBox(height: 12.h),
                TextField(
                  controller: _amount,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(labelText: 'amount'.tr()),
                ),
                SizedBox(height: 18.h),
                Text(
                  'category'.tr(),
                  style: TextStyle(
                    fontFamily: MyString.poppinsMedium,
                    fontWeight: FontWeight.w600,
                    fontSize: 13.sp,
                    color: colors.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: 8.h),
                SizedBox(
                  height: 64.h,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: TourExpenseCategory.values
                        .map(
                          (category) => TourCategoryChip(
                            category: category,
                            isSelected: category == _category,
                            onTap: () => setState(() => _category = category),
                          ),
                        )
                        .toList(),
                  ),
                ),
                SizedBox(height: 16.h),
                TextField(
                  controller: _note,
                  maxLines: 2,
                  decoration: InputDecoration(labelText: 'note_optional'.tr()),
                ),
                SizedBox(height: 14.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: MyColor.primary.withValues(alpha: .10),
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: Text(
                    'tour_private_notice'.tr(),
                    style: TextStyle(
                      fontFamily: MyString.poppinsRegular,
                      fontSize: 11.sp,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
                SizedBox(height: 20.h),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _submitting ? null : _save,
                    icon: _submitting
                        ? SizedBox(
                            width: 17.r,
                            height: 17.r,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.check_rounded),
                    label: Text('tour_save_personal'.tr()),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
