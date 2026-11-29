import 'package:image_picker/image_picker.dart';

enum AttachmentSource { camera, gallery, files }

class PickedAttachment {
  const PickedAttachment({
    required this.file,
    required this.size,
    required this.isImage,
  });
  final XFile file;
  final int size;
  final bool isImage;
  String get name => file.name;
  String get identity => '${file.path}:$name:$size';
}
