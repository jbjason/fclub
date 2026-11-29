import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/feature/common/presentation/widget/image_widgets/app_image.dart';
import 'package:fclub/feature/common/presentation/widget/image_widgets/app_image_source.dart';
import 'package:fclub/feature/common/presentation/widget/image_widgets/app_image_viewer.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../data/model/picked_attachment.dart';

class AttachmentTile extends StatelessWidget {
  const AttachmentTile({
    super.key,
    required this.attachment,
    required this.onRemove,
  });

  final PickedAttachment attachment;
  final VoidCallback? onRemove;

  void _preview(BuildContext context) {
    showAppImageViewer(
      context,
      images: [
        AppImageSource.memory(
          attachment.file.readAsBytes,
          title: attachment.name,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        if (attachment.isImage)
          AppImage.memory(
            attachment.file.readAsBytes,
            title: attachment.name,
            width: 34,
            height: 34,
            borderRadius: BorderRadius.circular(8),
            onTap: () => _preview(context),
          )
        else
          Icon(
            CupertinoIcons.doc,
            size: 22,
            color: colors.onSurfaceVariant,
          ),
        const SizedBox(width: 10),
        Expanded(
          child: CupertinoButton(
            padding: const EdgeInsets.symmetric(vertical: 8),
            alignment: Alignment.centerLeft,
            onPressed: attachment.isImage ? () => _preview(context) : null,
            child: Text(
              attachment.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 14, color: colors.onSurface),
            ),
          ),
        ),
        CupertinoButton(
          padding: const EdgeInsets.all(8),
          onPressed: onRemove,
          child: Semantics(
            label: 'attachments.remove'.tr(),
            child: const Icon(CupertinoIcons.minus_circle, size: 22),
          ),
        ),
      ],
    );
  }
}
