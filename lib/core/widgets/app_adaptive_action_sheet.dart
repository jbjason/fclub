import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AppSheetAction<T> {
  const AppSheetAction({
    required this.value,
    required this.label,
    this.icon,
    this.destructive = false,
  });

  final T value;
  final String label;
  final IconData? icon;
  final bool destructive;
}

abstract final class AppAdaptiveActionSheet {
  static Future<T?> show<T>(
    BuildContext context, {
    required List<AppSheetAction<T>> actions,
    required String cancelLabel,
    String? title,
  }) {
    if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      return showCupertinoModalPopup<T>(
        context: context,
        builder: (sheetContext) => CupertinoActionSheet(
          title: title == null ? null : Text(title),
          actions: actions
              .map(
                (action) => CupertinoActionSheetAction(
                  isDestructiveAction: action.destructive,
                  onPressed: () => Navigator.pop(sheetContext, action.value),
                  child: Text(action.label),
                ),
              )
              .toList(),
          cancelButton: CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(sheetContext),
            child: Text(cancelLabel),
          ),
        ),
      );
    }
    return showModalBottomSheet<T>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null)
              Padding(padding: const EdgeInsets.all(16), child: Text(title)),
            for (final action in actions)
              ListTile(
                leading: action.icon == null ? null : Icon(action.icon),
                title: Text(action.label),
                textColor: action.destructive
                    ? Theme.of(sheetContext).colorScheme.error
                    : null,
                onTap: () => Navigator.pop(sheetContext, action.value),
              ),
          ],
        ),
      ),
    );
  }
}
