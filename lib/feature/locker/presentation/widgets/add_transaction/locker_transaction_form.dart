import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/feature/locker/data/models/locker_participant.dart';
import 'package:fclub/feature/locker/data/models/locker_transaction.dart';
import 'package:fclub/feature/locker/presentation/widgets/locker_card_shell.dart';
import 'package:fclub/feature/locker/presentation/widgets/shared/locker_gradient_banner.dart';
import 'package:fclub/feature/locker/presentation/widgets/shared/locker_orbit_artwork.dart';
import 'package:fclub/feature/locker/presentation/widgets/shared/locker_section_title.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

typedef LockerTransactionSubmit =
    Future<void> Function({
      required LockerTransactionType type,
      required double amount,
      required String? participantId,
      String? note,
    });

class LockerTransactionForm extends StatefulWidget {
  const LockerTransactionForm({
    super.key,
    required this.participants,
    required this.currentParticipant,
    required this.isAdmin,
    required this.isSubmitting,
    required this.onSubmit,
  });

  final List<LockerParticipant> participants;
  final LockerParticipant? currentParticipant;
  final bool isAdmin;
  final bool isSubmitting;
  final LockerTransactionSubmit onSubmit;

  @override
  State<LockerTransactionForm> createState() => _LockerTransactionFormState();
}

class _LockerTransactionFormState extends State<LockerTransactionForm> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  LockerTransactionType _type = LockerTransactionType.expense;
  String? _participantId;

  Color _accent(AppThemeColors colors) =>
      _type == LockerTransactionType.expense ? colors.danger : colors.success;

  LinearGradient _submitGradient(bool isExpense) => isExpense
      ? const LinearGradient(
          colors: [Color(0xFF6B1633), Color(0xFFB83B4A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        )
      : const LinearGradient(
          colors: [Color(0xFF0C554B), Color(0xFF177A6B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );

  @override
  void initState() {
    super.initState();
    _participantId =
        widget.currentParticipant?.id ??
        (widget.participants.isEmpty ? null : widget.participants.first.id);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await widget.onSubmit(
      type: _type,
      amount: double.parse(_amountController.text.trim()),
      participantId: _participantId,
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final themeColors = context.appColors;
    final isExpense = _type == LockerTransactionType.expense;
    final accent = _accent(themeColors);

    return Form(
      key: _formKey,
      child: ListView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 22.h),
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            child: _TransactionHero(key: ValueKey(_type), type: _type),
          ),
          SizedBox(height: 12.h),
          LockerSectionTitle(
            title: 'locker_choose_transaction_type'.tr(),
            accentPair: [accent, themeColors.primary],
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(
                child: _TypeChoice(
                  key: const Key('locker-expense-option'),
                  label: 'locker_transaction_expense'.tr(),
                  caption: 'locker_money_out'.tr(),
                  icon: Icons.north_east_rounded,
                  accent: themeColors.danger,
                  selected: isExpense,
                  onTap: () =>
                      setState(() => _type = LockerTransactionType.expense),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: _TypeChoice(
                  key: const Key('locker-contribution-option'),
                  label: 'locker_transaction_contribution'.tr(),
                  caption: 'locker_money_in'.tr(),
                  icon: Icons.south_west_rounded,
                  accent: themeColors.success,
                  selected: !isExpense,
                  onTap: () => setState(
                    () => _type = LockerTransactionType.contribution,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          LockerCardShell(
            accent: accent,
            borderRadius: BorderRadius.circular(18.r),
            padding: EdgeInsets.all(13.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LockerSectionTitle(
                  title: 'locker_transaction_details'.tr(),
                  accentPair: [accent, themeColors.primary],
                ),
                SizedBox(height: 11.h),
                if (widget.isAdmin)
                  DropdownButtonFormField<String>(
                    initialValue: _participantId,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'locker_participant'.tr(),
                      prefixIcon: const Icon(Icons.person_outline_rounded),
                    ),
                    items: widget.participants
                        .map(
                          (participant) => DropdownMenuItem(
                            value: participant.id,
                            child: Text(
                              participant.username,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (value) =>
                        setState(() => _participantId = value),
                    validator: (value) => value == null
                        ? 'locker_choose_participant_error'.tr()
                        : null,
                  )
                else
                  _CurrentParticipantCard(
                    name:
                        widget.currentParticipant?.username ??
                        'locker_participant'.tr(),
                  ),
                SizedBox(height: 11.h),
                TextFormField(
                  key: const Key('locker-transaction-amount'),
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*\.?\d{0,2}'),
                    ),
                  ],
                  decoration: InputDecoration(
                    labelText: 'locker_amount'.tr(),
                    prefixIcon: const Icon(Icons.payments_outlined),
                    prefixText: '৳ ',
                  ),
                  validator: (value) {
                    final amount = double.tryParse(value?.trim() ?? '');
                    return amount == null || amount <= 0
                        ? 'locker_valid_amount_error'.tr()
                        : null;
                  },
                ),
                SizedBox(height: 11.h),
                TextFormField(
                  controller: _noteController,
                  minLines: 2,
                  maxLines: 4,
                  maxLength: 240,
                  decoration: InputDecoration(
                    labelText: 'locker_note_optional'.tr(),
                    alignLabelWithHint: true,
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(bottom: 34.h),
                      child: const Icon(Icons.edit_note_rounded),
                    ),
                  ),
                ),
                SizedBox(height: 8.h),
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: widget.isSubmitting
                        ? null
                        : _submitGradient(isExpense),
                    color: widget.isSubmitting
                        ? colorScheme.surfaceContainerHighest
                        : null,
                    borderRadius: BorderRadius.circular(14.r),
                    boxShadow: widget.isSubmitting
                        ? null
                        : [
                            BoxShadow(
                              color: accent.withValues(alpha: 0.22),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ],
                  ),
                  child: FilledButton.icon(
                    key: const Key('locker-transaction-submit'),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                    ),
                    onPressed: widget.isSubmitting ? null : _submit,
                    icon: widget.isSubmitting
                        ? CupertinoActivityIndicator(
                            radius: 8.r,
                            color: Colors.white,
                          )
                        : Icon(
                            widget.isAdmin
                                ? Icons.verified_rounded
                                : Icons.send_rounded,
                            size: 16.r,
                          ),
                    label: Text(
                      widget.isAdmin
                          ? 'locker_save_approved'.tr()
                          : 'locker_submit_review'.tr(),
                      style: TextStyle(
                        fontFamily: MyString.poppinsMedium,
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
    );
  }
}

class _TransactionHero extends StatelessWidget {
  const _TransactionHero({super.key, required this.type});

  final LockerTransactionType type;

  @override
  Widget build(BuildContext context) {
    final isExpense = type == LockerTransactionType.expense;
    final gradient = isExpense
        ? const LinearGradient(
            colors: [Color(0xFF281022), Color(0xFF4C152B), Color(0xFF9F1239)],
            stops: [0.0, 0.54, 1.0],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        : const LinearGradient(
            colors: [Color(0xFF0A2022), Color(0xFF0F4C45), Color(0xFF168F68)],
            stops: [0.0, 0.54, 1.0],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );

    return LockerGradientBanner(
      gradient: gradient,
      borderRadius: 20.r,
      padding: EdgeInsets.all(13.w),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.22),
                    ),
                  ),
                  child: Text(
                    (isExpense
                            ? 'locker_new_expense_kicker'
                            : 'locker_new_contribution_kicker')
                        .tr(),
                    style: TextStyle(
                      color: Colors.white,
                      fontFamily: MyString.rubikMedium,
                      fontSize: 7.5.sp,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.9,
                    ),
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  (isExpense
                          ? 'locker_expense_headline'
                          : 'locker_contribution_headline')
                      .tr(),
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: MyString.poppinsBold,
                    fontSize: 16.5.sp,
                    fontWeight: FontWeight.w800,
                    height: 1.12,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  (isExpense
                          ? 'locker_expense_description'
                          : 'locker_contribution_description')
                      .tr(),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.78),
                    fontFamily: MyString.rubikRegular,
                    fontSize: 9.sp,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          LockerOrbitArtwork(
            icon: isExpense
                ? Icons.receipt_long_rounded
                : Icons.savings_rounded,
            accent: Colors.white,
            size: 58,
            onDarkBanner: true,
          ),
        ],
      ),
    );
  }
}

class _TypeChoice extends StatelessWidget {
  const _TypeChoice({
    super.key,
    required this.label,
    required this.caption,
    required this.icon,
    required this.accent,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String caption;
  final IconData icon;
  final Color accent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = context.appColors.isDark;
    final baseSurface = isDark
        ? MyColor.darkSurfaceContainerHigh
        : colorScheme.surfaceContainerLowest;
    final radius = BorderRadius.circular(15.r);
    final selectedSurface = Color.lerp(
      baseSurface,
      accent,
      isDark ? 0.18 : 0.09,
    )!;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 190),
          padding: EdgeInsets.all(10.w),
          decoration: BoxDecoration(
            color: selected ? null : baseSurface,
            gradient: selected
                ? LinearGradient(
                    colors: [selectedSurface, baseSurface],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            borderRadius: radius,
            border: Border.all(
              color: selected
                  ? accent.withValues(alpha: isDark ? 0.65 : 0.50)
                  : colorScheme.outlineVariant.withValues(alpha: 0.45),
              width: selected ? 1.3 : 0.9,
            ),
            boxShadow: [
              BoxShadow(
                color: (selected ? accent : colorScheme.shadow).withValues(
                  alpha: selected ? (isDark ? 0.16 : 0.11) : 0.035,
                ),
                blurRadius: selected ? 14 : 8,
                offset: Offset(0, selected ? 5 : 2),
              ),
            ],
          ),
          child: Row(
            children: [
              LockerCardIcon(icon: icon, accent: accent, size: 32),
              SizedBox(width: 8.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: selected ? accent : colorScheme.onSurface,
                        fontFamily: MyString.poppinsMedium,
                        fontSize: 10.5.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colorScheme.onSurfaceVariant,
                        fontFamily: MyString.rubikRegular,
                        fontSize: 8.sp,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                Icon(Icons.check_circle_rounded, color: accent, size: 15.r),
            ],
          ),
        ),
      ),
    );
  }
}

class _CurrentParticipantCard extends StatelessWidget {
  const _CurrentParticipantCard({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final themeColors = context.appColors;
    const gradients = AppThemeColors.avatarGradients;
    final avatarGradient = gradients[name.hashCode.abs() % gradients.length];
    final accent = themeColors.isDark
        ? themeColors.secondary
        : themeColors.primary;

    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: themeColors.isDark ? 0.10 : 0.06),
        borderRadius: BorderRadius.circular(13.r),
        border: Border.all(
          color: accent.withValues(alpha: themeColors.isDark ? 0.24 : 0.18),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 34.r,
            height: 34.r,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: avatarGradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.person_outline_rounded,
              color: Colors.white,
              size: 17.r,
            ),
          ),
          SizedBox(width: 9.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontFamily: MyString.poppinsMedium,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'locker_submitted_for_you'.tr(),
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontFamily: MyString.rubikRegular,
                    fontSize: 8.2.sp,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.lock_rounded, color: accent, size: 15.r),
        ],
      ),
    );
  }
}
