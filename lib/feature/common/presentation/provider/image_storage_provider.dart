import 'package:flutter/foundation.dart';
import '../../data/image_storage_exception.dart';
import '../../data/model/picked_attachment.dart';
import '../../data/model/remote_image_file.dart';
import '../../data/model/remote_image_folder.dart';
import '../../data/model/remote_image_upload_result.dart';
import '../../data/repository/image_storage_repository.dart';

class ImageStorageProvider extends ChangeNotifier {
  ImageStorageProvider(this._repository);

  final ImageStorageRepository _repository;

  bool _busy = false, _disposed = false;
  double? _progress;
  String? _errorKey, _serverMessage;
  RemoteImageFolder? _lastFolder;
  final List<RemoteImageFile> _uploadedFiles = [];

  bool get busy => _busy;
  double? get progress => _progress;
  String? get errorKey => _errorKey;
  String? get serverMessage => _serverMessage;
  RemoteImageFolder? get lastFolder => _lastFolder;
  List<RemoteImageFile> get uploadedFiles => List.unmodifiable(_uploadedFiles);

  void clearError() {
    if (_disposed || (_errorKey == null && _serverMessage == null)) return;
    _errorKey = null;
    _serverMessage = null;
    notifyListeners();
  }

  void reset() {
    if (_disposed) return;
    _busy = false;
    _progress = null;
    _errorKey = null;
    _serverMessage = null;
    _lastFolder = null;
    _uploadedFiles.clear();
    notifyListeners();
  }

  Future<RemoteImageFolder?> createFolder({
    required String name,
    int? parentId,
  }) => _run(() async {
    final folder = await _repository.createFolder(name: name, parentId: parentId);
    _lastFolder = folder;
    return folder;
  });

  Future<RemoteImageFolder?> renameOrMoveFolder({
    required int folderId,
    String? name,
    int? parentId,
    bool moveToRoot = false,
  }) => _run(() async {
    final folder = await _repository.renameOrMoveFolder(
      folderId: folderId,
      name: name,
      parentId: parentId,
      moveToRoot: moveToRoot,
    );
    if (_lastFolder?.id == folderId) _lastFolder = folder;
    return folder;
  });

  Future<bool> deleteFolder(int folderId) async {
    final result = await _run<bool>(() async {
      await _repository.deleteFolder(folderId);
      if (_lastFolder?.id == folderId) _lastFolder = null;
      _uploadedFiles.removeWhere((file) => file.folderId == folderId);
      return true;
    });
    return result == true;
  }

  Future<RemoteImageUploadResult?> uploadTaskImages({
    required List<PickedAttachment> files,
    int? existingFolderId,
    String folderName = ImageStorageRepository.defaultTasksFolderName,
    int? parentFolderId,
  }) => _run(() async {
    final result = await _repository.uploadToFolder(
      files: files,
      existingFolderId: existingFolderId,
      folderName: folderName,
      parentFolderId: parentFolderId,
      onSendProgress: _updateProgress,
    );
    if (result.folder != null) _lastFolder = result.folder;
    _uploadedFiles
      ..clear()
      ..addAll(result.files);
    return result;
  }, trackProgress: true);

  Future<RemoteImageFile?> renameOrMoveFile({
    required int fileId,
    String? name,
    int? folderId,
    bool moveToRoot = false,
  }) => _run(() async {
    final updated = await _repository.renameOrMoveFile(
      fileId: fileId,
      name: name,
      folderId: folderId,
      moveToRoot: moveToRoot,
    );
    _replaceTrackedFile(updated);
    return updated;
  });

  Future<RemoteImageFile?> replaceFile({
    required int fileId,
    required PickedAttachment file,
    String? name,
    int? folderId,
    bool moveToRoot = false,
  }) => _run(() async {
    final updated = await _repository.replaceFile(
      fileId: fileId,
      file: file,
      name: name,
      folderId: folderId,
      moveToRoot: moveToRoot,
      onSendProgress: _updateProgress,
    );
    _replaceTrackedFile(updated);
    return updated;
  }, trackProgress: true);

  Future<bool> deleteFile(int fileId) async {
    final result = await _run<bool>(() async {
      await _repository.deleteFile(fileId);
      _uploadedFiles.removeWhere((file) => file.id == fileId);
      return true;
    });
    return result == true;
  }

  /// Uploads task images to a single folder first, then executes [persist].
  Future<T?> uploadThenPersist<T>({
    required List<PickedAttachment> files,
    required Future<T> Function(RemoteImageUploadResult? uploaded) persist,
    int? existingFolderId,
    String folderName = ImageStorageRepository.defaultTasksFolderName,
    int? parentFolderId,
    String Function(Object error)? mapPersistErrorKey,
  }) => _run(() async {
    final outcome = await _repository.uploadThenPersist<T>(
      files: files,
      existingFolderId: existingFolderId,
      folderName: folderName,
      parentFolderId: parentFolderId,
      onSendProgress: _updateProgress,
      persist: (uploaded) async {
        if (uploaded != null) {
          if (uploaded.folder != null) _lastFolder = uploaded.folder;
          _uploadedFiles
            ..clear()
            ..addAll(uploaded.files);
        }
        try {
          return await persist(uploaded);
        } catch (error) {
          _uploadedFiles.clear();
          if (mapPersistErrorKey != null && error is! ImageStorageException) {
            throw _MappedPersistFailure(mapPersistErrorKey(error));
          }
          rethrow;
        }
      },
    );
    return outcome;
  }, trackProgress: files.isNotEmpty);

  void _replaceTrackedFile(RemoteImageFile updated) {
    final index = _uploadedFiles.indexWhere((item) => item.id == updated.id);
    if (index != -1) _uploadedFiles[index] = updated;
  }

  void _updateProgress(int sent, int total) {
    if (_disposed || total <= 0) return;
    _progress = (sent / total).clamp(0.0, 1.0);
    notifyListeners();
  }

  Future<T?> _run<T>(
    Future<T> Function() action, {
    bool trackProgress = false,
  }) async {
    if (_busy || _disposed) return null;
    _busy = true;
    _progress = trackProgress ? 0.0 : null;
    _errorKey = null;
    _serverMessage = null;
    notifyListeners();
    try {
      return await action();
    } on _MappedPersistFailure catch (error) {
      if (!_disposed) _errorKey = error.key;
      return null;
    } on ImageStorageException catch (error) {
      if (!_disposed) {
        _errorKey = error.l10nKey;
        _serverMessage = error.serverMessage;
      }
      return null;
    } catch (error) {
      if (!_disposed) _errorKey = imageStorageErrorKey(error);
      return null;
    } finally {
      if (!_disposed) {
        _busy = false;
        _progress = null;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class _MappedPersistFailure implements Exception {
  const _MappedPersistFailure(this.key);
  final String key;
}
