import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import '../../../data/model/picked_attachment.dart';

Future<AttachmentSource?> showAttachmentSourceSheet(
  BuildContext context, {
  bool allowFiles = true,
}) => showCupertinoModalPopup<AttachmentSource>(
  context: context,
  builder: (sheet) => CupertinoActionSheet(
    title: Text(
      'attachments.choose_source'.tr(),
      style: const TextStyle(fontSize: 13),
    ),
    actions: [
      CupertinoActionSheetAction(
        onPressed: () => Navigator.pop(sheet, AttachmentSource.camera),
        child: Text(
          'attachments.camera'.tr(),
          style: const TextStyle(fontSize: 16),
        ),
      ),
      CupertinoActionSheetAction(
        onPressed: () => Navigator.pop(sheet, AttachmentSource.gallery),
        child: Text(
          'attachments.gallery'.tr(),
          style: const TextStyle(fontSize: 16),
        ),
      ),
      if (allowFiles)
        CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(sheet, AttachmentSource.files),
          child: Text(
            'attachments.files'.tr(),
            style: const TextStyle(fontSize: 16),
          ),
        ),
    ],
    cancelButton: CupertinoActionSheetAction(
      onPressed: () => Navigator.pop(sheet),
      child: Text(
        'cancel'.tr(),
        style: const TextStyle(fontSize: 16),
      ),
    ),
  ),
);
