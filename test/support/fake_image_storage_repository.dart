import 'package:dio/dio.dart';
import 'package:fclub/feature/common/data/model/picked_attachment.dart';
import 'package:fclub/feature/common/data/model/remote_image_file.dart';
import 'package:fclub/feature/common/data/model/remote_image_folder.dart';
import 'package:fclub/feature/common/data/model/remote_image_upload_result.dart';
import 'package:fclub/feature/common/data/repository/image_storage_repository.dart';

class FakeImageStorageRepository implements ImageStorageRepository {
  int _nextId = 1;
  int? cachedFolderId;
  final folders = <RemoteImageFolder>[];
  final files = <RemoteImageFile>[];
  final deletedFileIds = <int>[];
  final deletedFolderIds = <int>[];
  Object? error;

  @override
  Future<RemoteImageFolder> createFolder({
    required String name,
    int? parentId,
  }) async {
    if (error != null) throw error!;
    final folder = RemoteImageFolder(
      id: _nextId++,
      name: name,
      parentId: parentId,
    );
    folders.add(folder);
    cachedFolderId = folder.id;
    return folder;
  }

  @override
  Future<RemoteImageFolder> renameOrMoveFolder({
    required int folderId,
    String? name,
    int? parentId,
    bool moveToRoot = false,
  }) async {
    if (error != null) throw error!;
    final index = folders.indexWhere((item) => item.id == folderId);
    final updated = RemoteImageFolder(
      id: folderId,
      name: name ?? folders[index].name,
      parentId: moveToRoot ? null : (parentId ?? folders[index].parentId),
    );
    if (index != -1) folders[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteFolder(int folderId) async {
    if (error != null) throw error!;
    deletedFolderIds.add(folderId);
    folders.removeWhere((item) => item.id == folderId);
    if (cachedFolderId == folderId) cachedFolderId = null;
  }

  @override
  Future<RemoteImageUploadResult> uploadToFolder({
    required List<PickedAttachment> files,
    int? existingFolderId,
    String folderName = ImageStorageRepository.defaultTasksFolderName,
    int? parentFolderId,
    ProgressCallback? onSendProgress,
  }) async {
    if (error != null) throw error!;
    var folderCreated = false;
    final int folderId;
    if (existingFolderId != null) {
      folderId = existingFolderId;
    } else if (cachedFolderId != null) {
      folderId = cachedFolderId!;
    } else {
      final created = await createFolder(
        name: folderName,
        parentId: parentFolderId,
      );
      folderCreated = true;
      folderId = created.id;
    }

    final uploaded = <RemoteImageFile>[];
    for (final attachment in files) {
      final id = _nextId++;
      final path = 'users/1/file_$id-${attachment.name}';
      final file = RemoteImageFile(
        id: id,
        name: attachment.name,
        folderId: folderId,
        path: path,
        url: 'https://filemanager.deshiomart.com/storage/$path',
        mimeType: 'image/png',
        size: attachment.size,
      );
      this.files.add(file);
      uploaded.add(file);
    }
    return RemoteImageUploadResult(
      folderId: folderId,
      folder: folders.where((item) => item.id == folderId).firstOrNull,
      files: uploaded,
      folderCreated: folderCreated,
    );
  }

  @override
  Future<RemoteImageFile> renameOrMoveFile({
    required int fileId,
    String? name,
    int? folderId,
    bool moveToRoot = false,
  }) async {
    if (error != null) throw error!;
    final index = files.indexWhere((item) => item.id == fileId);
    final existing = files[index];
    final updated = RemoteImageFile(
      id: existing.id,
      name: name ?? existing.name,
      folderId: moveToRoot ? null : (folderId ?? existing.folderId),
      path: existing.path,
      url: existing.url,
      mimeType: existing.mimeType,
      size: existing.size,
    );
    files[index] = updated;
    return updated;
  }

  @override
  Future<RemoteImageFile> replaceFile({
    required int fileId,
    required PickedAttachment file,
    String? name,
    int? folderId,
    bool moveToRoot = false,
    ProgressCallback? onSendProgress,
  }) async {
    if (error != null) throw error!;
    final index = files.indexWhere((item) => item.id == fileId);
    final existing = files[index];
    final updated = RemoteImageFile(
      id: existing.id,
      name: name ?? file.name,
      folderId: moveToRoot ? null : (folderId ?? existing.folderId),
      path: 'users/1/replaced_$fileId-${file.name}',
      url:
          'https://filemanager.deshiomart.com/storage/users/1/replaced_$fileId-${file.name}',
      mimeType: 'image/png',
      size: file.size,
    );
    files[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteFile(int fileId) async {
    if (error != null) throw error!;
    deletedFileIds.add(fileId);
    files.removeWhere((item) => item.id == fileId);
  }

  @override
  Future<T> uploadThenPersist<T>({
    required List<PickedAttachment> files,
    required Future<T> Function(RemoteImageUploadResult? uploaded) persist,
    int? existingFolderId,
    String folderName = ImageStorageRepository.defaultTasksFolderName,
    int? parentFolderId,
    ProgressCallback? onSendProgress,
  }) async {
    if (files.isEmpty) return persist(null);
    final uploaded = await uploadToFolder(
      files: files,
      existingFolderId: existingFolderId,
      folderName: folderName,
      parentFolderId: parentFolderId,
      onSendProgress: onSendProgress,
    );
    try {
      return await persist(uploaded);
    } catch (_) {
      for (final file in uploaded.files) {
        await deleteFile(file.id);
      }
      rethrow;
    }
  }
}
