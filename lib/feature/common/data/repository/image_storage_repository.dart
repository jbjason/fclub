import 'package:dio/dio.dart';
import 'package:fclub/feature/settings/data/settings_hive_box.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../model/picked_attachment.dart';
import '../model/remote_image_file.dart';
import '../model/remote_image_folder.dart';
import '../model/remote_image_upload_result.dart';
import '../service/remote_image_api_client.dart';

abstract interface class ImageStorageRepository {
  static const String defaultTasksFolderName = 'tasks';

  Future<RemoteImageFolder> createFolder({
    required String name,
    int? parentId,
  });

  Future<RemoteImageFolder> renameOrMoveFolder({
    required int folderId,
    String? name,
    int? parentId,
    bool moveToRoot = false,
  });

  Future<void> deleteFolder(int folderId);

  /// Uploads images to a single destination folder, creating the folder first
  /// when [existingFolderId] is not already stored.
  Future<RemoteImageUploadResult> uploadToFolder({
    required List<PickedAttachment> files,
    int? existingFolderId,
    String folderName = defaultTasksFolderName,
    int? parentFolderId,
    ProgressCallback? onSendProgress,
  });

  Future<RemoteImageFile> renameOrMoveFile({
    required int fileId,
    String? name,
    int? folderId,
    bool moveToRoot = false,
  });

  Future<RemoteImageFile> replaceFile({
    required int fileId,
    required PickedAttachment file,
    String? name,
    int? folderId,
    bool moveToRoot = false,
    ProgressCallback? onSendProgress,
  });

  Future<void> deleteFile(int fileId);

  /// Runs image API upload first, then executes [persist] (e.g. Firestore save).
  /// If [files] is empty, skips the image API and calls `persist(null)`.
  /// If [persist] fails after uploading, uploaded remote files are cleaned up
  /// best-effort before rethrowing.
  Future<T> uploadThenPersist<T>({
    required List<PickedAttachment> files,
    required Future<T> Function(RemoteImageUploadResult? uploaded) persist,
    int? existingFolderId,
    String folderName = ImageStorageRepository.defaultTasksFolderName,
    int? parentFolderId,
    ProgressCallback? onSendProgress,
  });
}

class ApiImageStorageRepository implements ImageStorageRepository {
  ApiImageStorageRepository({RemoteImageApiClient? client})
    : _client = client ?? RemoteImageApiClient();

  final RemoteImageApiClient _client;
  final Map<String, RemoteImageFolder> _sessionFolders = {};

  String _cacheKey(String name, int? parentId) => '${parentId ?? 'root'}:$name';
  String _hiveKey(String key) => 'image_folder_$key';

  int? _readStoredFolderId(String key) {
    final memory = _sessionFolders[key]?.id;
    if (memory != null) return memory;
    if (!Hive.isBoxOpen(SettingsHiveBox.boxName)) return null;
    final stored = Hive.box<dynamic>(SettingsHiveBox.boxName).get(_hiveKey(key));
    return stored is int ? stored : null;
  }

  void _storeFolder(RemoteImageFolder folder) {
    final key = _cacheKey(folder.name, folder.parentId);
    _sessionFolders[key] = folder;
    if (Hive.isBoxOpen(SettingsHiveBox.boxName)) {
      Hive.box<dynamic>(SettingsHiveBox.boxName).put(_hiveKey(key), folder.id);
    }
  }

  void _forgetFolder(int folderId) {
    final removedKeys = [
      for (final entry in _sessionFolders.entries)
        if (entry.value.id == folderId) entry.key,
    ];
    _sessionFolders.removeWhere((_, value) => value.id == folderId);
    if (Hive.isBoxOpen(SettingsHiveBox.boxName)) {
      final box = Hive.box<dynamic>(SettingsHiveBox.boxName);
      for (final key in removedKeys) {
        box.delete(_hiveKey(key));
      }
      for (final boxKey in box.keys.toList()) {
        if (boxKey is String &&
            boxKey.startsWith('image_folder_') &&
            box.get(boxKey) == folderId) {
          box.delete(boxKey);
        }
      }
    }
  }

  @override
  Future<RemoteImageFolder> createFolder({
    required String name,
    int? parentId,
  }) async {
    final folder = await _client.createFolder(name: name, parentId: parentId);
    _storeFolder(folder);
    return folder;
  }

  @override
  Future<RemoteImageFolder> renameOrMoveFolder({
    required int folderId,
    String? name,
    int? parentId,
    bool moveToRoot = false,
  }) async {
    final updated = await _client.updateFolder(
      folderId: folderId,
      name: name,
      parentId: parentId,
      moveToRoot: moveToRoot,
    );
    _forgetFolder(folderId);
    _storeFolder(updated);
    return updated;
  }

  @override
  Future<void> deleteFolder(int folderId) async {
    await _client.deleteFolder(folderId);
    _forgetFolder(folderId);
  }

  @override
  Future<RemoteImageUploadResult> uploadToFolder({
    required List<PickedAttachment> files,
    int? existingFolderId,
    String folderName = ImageStorageRepository.defaultTasksFolderName,
    int? parentFolderId,
    ProgressCallback? onSendProgress,
  }) async {
    RemoteImageFolder? folder;
    var createdNow = false;
    final int targetFolderId;

    if (existingFolderId != null) {
      targetFolderId = existingFolderId;
    } else {
      final cleanName = folderName.trim().isEmpty
          ? ImageStorageRepository.defaultTasksFolderName
          : folderName.trim();
      final key = _cacheKey(cleanName, parentFolderId);
      final cachedId = _readStoredFolderId(key);
      if (cachedId != null) {
        folder = _sessionFolders[key];
        targetFolderId = cachedId;
      } else {
        folder = await createFolder(name: cleanName, parentId: parentFolderId);
        targetFolderId = folder.id;
        createdNow = true;
      }
    }

    final uploaded = await _client.uploadFiles(
      files: files,
      folderId: targetFolderId,
      onSendProgress: onSendProgress,
    );

    return RemoteImageUploadResult(
      folderId: targetFolderId,
      folder: folder,
      files: uploaded,
      folderCreated: createdNow,
    );
  }

  @override
  Future<RemoteImageFile> renameOrMoveFile({
    required int fileId,
    String? name,
    int? folderId,
    bool moveToRoot = false,
  }) => _client.updateFile(
    fileId: fileId,
    name: name,
    folderId: folderId,
    moveToRoot: moveToRoot,
  );

  @override
  Future<RemoteImageFile> replaceFile({
    required int fileId,
    required PickedAttachment file,
    String? name,
    int? folderId,
    bool moveToRoot = false,
    ProgressCallback? onSendProgress,
  }) => _client.replaceFile(
    fileId: fileId,
    file: file,
    name: name,
    folderId: folderId,
    moveToRoot: moveToRoot,
    onSendProgress: onSendProgress,
  );

  @override
  Future<void> deleteFile(int fileId) => _client.deleteFile(fileId);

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
        try {
          await deleteFile(file.id);
        } catch (_) {
          // Best-effort cleanup of newly uploaded files after Firestore failure.
        }
      }
      rethrow;
    }
  }
}
