import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/widgets/app_ios_sheet_shell.dart';
import 'package:fclub/core/widgets/app_picker_option.dart';
import 'package:flutter/cupertino.dart';

class AppIosPickerSheet<T> extends StatefulWidget {
  const AppIosPickerSheet({
    super.key,
    required this.options,
    required this.initialIndex,
  });

  final List<AppPickerOption<T>> options;
  final int initialIndex;

  @override
  State<AppIosPickerSheet<T>> createState() => _AppIosPickerSheetState<T>();
}

class _AppIosPickerSheetState<T> extends State<AppIosPickerSheet<T>> {
  late final FixedExtentScrollController _controller;
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _controller = FixedExtentScrollController(initialItem: _index);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppIosSheetShell(
      child: SizedBox(
        height: 270,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CupertinoButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('cancel'.tr()),
                ),
                CupertinoButton(
                  onPressed: () =>
                      Navigator.pop(context, widget.options[_index].value),
                  child: Text('done'.tr()),
                ),
              ],
            ),
            Expanded(
              child: CupertinoPicker(
                scrollController: _controller,
                itemExtent: 40,
                onSelectedItemChanged: (value) => _index = value,
                children: widget.options
                    .map((option) => Center(child: Text(option.label)))
                    .toList(growable: false),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
