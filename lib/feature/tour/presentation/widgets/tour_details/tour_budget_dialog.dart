import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';

class TourBudgetDialog extends StatefulWidget {
  const TourBudgetDialog({super.key, required this.initialValue});

  final double initialValue;

  @override
  State<TourBudgetDialog> createState() => _TourBudgetDialogState();
}

class _TourBudgetDialogState extends State<TourBudgetDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialValue.toStringAsFixed(0),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      return CupertinoAlertDialog(
        title: Text('tour_total_budget'.tr()),
        content: Column(
          children: [
            const SizedBox(height: 12),
            CupertinoTextField(
              controller: _controller,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              prefix: const Padding(
                padding: EdgeInsets.only(left: 8),
                child: Text('৳ '),
              ),
            ),
            const SizedBox(height: 12),
            Text('tour_budget_update_hint'.tr()),
          ],
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: Text('cancel'.tr()),
          ),
          CupertinoDialogAction(
            onPressed: () {
              final amount = double.tryParse(_controller.text.trim());
              if (amount != null && amount > 0) Navigator.pop(context, amount);
            },
            child: Text('save'.tr()),
          ),
        ],
      );
    }
    return AlertDialog(
      icon: const Icon(Icons.savings_rounded, color: MyColor.warning),
      title: Text(
        'tour_total_budget'.tr(),
        style: const TextStyle(fontFamily: MyString.poppinsBold),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(prefixText: '৳ '),
          ),
          const SizedBox(height: 12),
          Text(
            'tour_budget_update_hint'.tr(),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('cancel'.tr()),
        ),
        FilledButton(
          onPressed: () {
            final amount = double.tryParse(_controller.text.trim());
            if (amount != null && amount > 0) Navigator.pop(context, amount);
          },
          child: Text('save'.tr()),
        ),
      ],
    );
  }
}
