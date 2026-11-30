import 'package:fclub/core/widgets/app_ios_picker_sheet.dart';
import 'package:fclub/core/widgets/app_picker_option.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

export 'package:fclub/core/widgets/app_picker_option.dart';

/// A form-aware wheel picker on iOS and a dropdown on Android.
class AppAdaptivePickerField<T> extends FormField<T> {
  AppAdaptivePickerField({
    super.key,
    required List<AppPickerOption<T>> options,
    required InputDecoration decoration,
    required ValueChanged<T?> onChanged,
    super.initialValue,
    super.validator,
    super.enabled = true,
    bool isExpanded = true,
  }) : super(
         builder: (field) {
           final context = field.context;
           final isApple =
               defaultTargetPlatform == TargetPlatform.iOS ||
               defaultTargetPlatform == TargetPlatform.macOS;
           if (!isApple) {
             return DropdownButtonFormField<T>(
               initialValue: field.value,
               isExpanded: isExpanded,
               decoration: decoration.copyWith(errorText: field.errorText),
               items: options
                   .map(
                     (option) => DropdownMenuItem<T>(
                       value: option.value,
                       child: Text(
                         option.label,
                         overflow: TextOverflow.ellipsis,
                       ),
                     ),
                   )
                   .toList(),
               onChanged: enabled
                   ? (value) {
                       field.didChange(value);
                       onChanged(value);
                     }
                   : null,
             );
           }

           final selected = options.where(
             (option) => option.value == field.value,
           );
           return InkWell(
             onTap: !enabled || options.isEmpty
                 ? null
                 : () async {
                     final initialIndex = options.indexWhere(
                       (option) => option.value == field.value,
                     );
                     final selectedValue = await showCupertinoModalPopup<T>(
                       context: context,
                       builder: (_) => AppIosPickerSheet<T>(
                         options: options,
                         initialIndex: initialIndex < 0 ? 0 : initialIndex,
                       ),
                     );
                     if (field.mounted && selectedValue != null) {
                       field.didChange(selectedValue);
                       onChanged(selectedValue);
                     }
                   },
             child: InputDecorator(
               decoration: decoration.copyWith(
                 errorText: field.errorText,
                 enabled: enabled,
                 suffixIcon: const Icon(
                   CupertinoIcons.chevron_up_chevron_down,
                   size: 16,
                 ),
               ),
               isEmpty: selected.isEmpty,
               child: Text(
                 selected.isEmpty ? '' : selected.first.label,
                 maxLines: 1,
                 overflow: TextOverflow.ellipsis,
               ),
             ),
           );
         },
       );
}
