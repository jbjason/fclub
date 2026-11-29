import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/core/widgets/feature_ambient_background.dart';
import 'package:fclub/feature/locker/presentation/provider/locker_provider.dart';
import 'package:fclub/feature/locker/presentation/widgets/add_transaction/locker_transaction_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class LockerAddTransactionScreen extends StatelessWidget {
  const LockerAddTransactionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LockerProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final themeColors = context.appColors;
    final accent = themeColors.isDark
        ? themeColors.secondary
        : themeColors.primary;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: colorScheme.surface.withValues(alpha: 0.90),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('locker_add_transaction'.tr()),
            Text(
              'locker_ledger_kicker'.tr(),
              style: TextStyle(
                color: accent,
                fontFamily: MyString.rubikMedium,
                fontSize: 8.sp,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.3,
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: colorScheme.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
      ),
      body: SafeArea(
        child: FeatureAmbientBackground(
          accent: themeColors.secondary,
          secondaryAccent: themeColors.primary,
          child: LockerTransactionForm(
            participants: provider.participants,
            currentParticipant: provider.currentParticipant,
            isAdmin: provider.isAdmin,
            isSubmitting: provider.isSubmitting,
            onSubmit:
                ({
                  required type,
                  required amount,
                  required participantId,
                  note,
                }) async {
                  try {
                    await context.read<LockerProvider>().submitTransaction(
                      type: type,
                      amount: amount,
                      participantId: participantId,
                      note: note,
                    );
                    if (context.mounted) Navigator.pop(context);
                  } catch (error) {
                    if (!context.mounted) return;
                    final message = provider.actionError ?? '$error';
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(message)));
                  }
                },
          ),
        ),
      ),
    );
  }
}
