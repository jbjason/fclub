import '../model/picked_attachment.dart';

abstract interface class AttachmentRepository {
  Future<List<PickedAttachment>> pick(
    AttachmentSource source, {
    required bool multiple,
    required int limit,
  });
  Future<List<PickedAttachment>> recoverLost();
}
