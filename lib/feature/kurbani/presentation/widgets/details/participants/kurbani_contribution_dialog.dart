import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/feature/kurbani/data/models/kurbani_participant.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class KurbaniContributionResult {
  const KurbaniContributionResult({required this.amount, required this.status});

  final double amount;
  final KurbaniPaidStatus status;
}

Future<KurbaniContributionResult?> showKurbaniContributionDialog({
  required BuildContext context,
  required String title,
  required double amount,
  required KurbaniPaidStatus initialStatus,
  required bool allowStatus,
}) async {
  final controller = TextEditingController(
    text: amount <= 0 ? '' : amount.toStringAsFixed(0),
  );
  var status = initialStatus;
  final isApple =
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;
  Widget content(void Function(void Function()) setDialogState) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      TextField(
        controller: controller,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: 'kurbani_contribution'.tr(),
          prefixText: '৳ ',
        ),
      ),
      if (allowStatus) ...[
        const SizedBox(height: 13),
        isApple
            ? CupertinoSlidingSegmentedControl<KurbaniPaidStatus>(
                groupValue: status,
                children: {
                  KurbaniPaidStatus.pending: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text('kurbani_pending'.tr()),
                  ),
                  KurbaniPaidStatus.paid: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text('kurbani_paid'.tr()),
                  ),
                },
                onValueChanged: (value) {
                  if (value != null) setDialogState(() => status = value);
                },
              )
            : SegmentedButton<KurbaniPaidStatus>(
                segments: [
                  ButtonSegment(
                    value: KurbaniPaidStatus.pending,
                    label: Text('kurbani_pending'.tr()),
                  ),
                  ButtonSegment(
                    value: KurbaniPaidStatus.paid,
                    label: Text('kurbani_paid'.tr()),
                  ),
                ],
                selected: {status},
                onSelectionChanged: (value) =>
                    setDialogState(() => status = value.first),
              ),
      ],
    ],
  );
  void save(BuildContext dialogContext) {
    final value = double.tryParse(controller.text.trim()) ?? 0;
    if (value <= 0) return;
    Navigator.pop(
      dialogContext,
      KurbaniContributionResult(amount: value, status: status),
    );
  }

  Widget builder(BuildContext dialogContext) => StatefulBuilder(
    builder: (context, setDialogState) => isApple
        ? CupertinoAlertDialog(
            title: Text(title),
            content: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: content(setDialogState),
            ),
            actions: [
              CupertinoDialogAction(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text('cancel'.tr()),
              ),
              CupertinoDialogAction(
                onPressed: () => save(dialogContext),
                child: Text('save'.tr()),
              ),
            ],
          )
        : AlertDialog(
            icon: const Icon(Icons.savings_rounded, color: MyColor.success),
            title: Text(title),
            content: content(setDialogState),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text('cancel'.tr()),
              ),
              FilledButton(
                onPressed: () => save(dialogContext),
                child: Text('save'.tr()),
              ),
            ],
          ),
  );
  KurbaniContributionResult? result;
  if (isApple) {
    result = await showCupertinoDialog<KurbaniContributionResult>(
      context: context,
      builder: builder,
    );
  } else {
    result = await showDialog<KurbaniContributionResult>(
      context: context,
      builder: builder,
    );
  }
  controller.dispose();
  return result;
}
