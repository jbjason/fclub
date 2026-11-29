import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../provider/attachment_selection_controller.dart';
import 'attachment_source_sheet.dart';
import 'attachment_tile.dart';

class AttachmentPicker extends StatelessWidget {
  const AttachmentPicker({
    super.key,
    required this.controller,
    this.enabled = true,
    this.allowFiles = true,
    this.localOnly = true,
  });
  final AttachmentSelectionController controller;
  final bool enabled, allowFiles, localOnly;

  Future<void> _pick(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final source = await showAttachmentSourceSheet(
      context,
      allowFiles: allowFiles,
    );
    if (source != null && context.mounted) await controller.pick(source);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final item in controller.items)
            AttachmentTile(
              attachment: item,
              onRemove: enabled && !controller.busy
                  ? () => controller.remove(item)
                  : null,
            ),
          CupertinoButton(
            onPressed: enabled && !controller.busy ? () => _pick(context) : null,
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: controller.busy
                ? const CupertinoActivityIndicator()
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(CupertinoIcons.paperclip, size: 20),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'attachments.add'.tr(),
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
          ),
          if (controller.errorKey != null)
            Text(
              controller.errorKey!.tr(),
              style: TextStyle(
                fontSize: 13,
                color: colors.error,
              ),
            ),
          Text(
            (localOnly ? 'attachments.local_only' : 'attachments.upload_on_save')
                .tr(),
            style: TextStyle(
              fontSize: 12,
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
