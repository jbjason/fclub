import 'remote_image_file.dart';
import 'remote_image_folder.dart';

class RemoteImageUploadResult {
  const RemoteImageUploadResult({
    required this.files,
    required this.folderId,
    this.folder,
    this.folderCreated = false,
  });

  final int folderId;
  final RemoteImageFolder? folder;
  final List<RemoteImageFile> files;
  final bool folderCreated;

  String get primaryUrl => files.isEmpty ? '' : files.first.url;
  String get primaryPath => files.isEmpty ? '' : files.first.path;
  List<String> get urls => [for (final file in files) file.url];
  List<String> get paths => [for (final file in files) file.path];
}
