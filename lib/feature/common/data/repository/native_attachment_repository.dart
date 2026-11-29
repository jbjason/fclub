import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../model/picked_attachment.dart';
import 'attachment_repository.dart';

class NativeAttachmentRepository implements AttachmentRepository {
  NativeAttachmentRepository({ImagePicker? images})
    : _images = images ?? ImagePicker();
  final ImagePicker _images;

  Future<List<PickedAttachment>> _map(
    List<XFile> files, {
    bool images = false,
  }) async => Future.wait(
    files.map(
      (file) async => PickedAttachment(
        file: file,
        size: await file.length(),
        isImage:
            images ||
            RegExp(
              r'\.(jpe?g|png|webp|gif|heic|heif)$',
              caseSensitive: false,
            ).hasMatch(file.name),
      ),
    ),
  );

  @override
  Future<List<PickedAttachment>> pick(
    AttachmentSource source, {
    required bool multiple,
    required int limit,
  }) async {
    if (source == AttachmentSource.files) {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: multiple,
        withData: kIsWeb,
      );
      return _map(result?.xFiles ?? []);
    }
    if (source == AttachmentSource.gallery && multiple && limit > 1) {
      return _map(
        await _images.pickMultiImage(
          maxWidth: 1600,
          imageQuality: 80,
          requestFullMetadata: false,
          limit: limit,
        ),
        images: true,
      );
    }
    final file = await _images.pickImage(
      source: source == AttachmentSource.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 80,
      requestFullMetadata: false,
    );
    return _map(file == null ? [] : [file], images: true);
  }

  @override
  Future<List<PickedAttachment>> recoverLost() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return [];
    final response = await _images.retrieveLostData();
    if (response.exception != null) throw response.exception!;
    return _map(response.files ?? [], images: true);
  }
}
