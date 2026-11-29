import 'package:dio/dio.dart';
import 'package:fclub/core/constants/my_api_url.dart';
import '../image_storage_exception.dart';
import '../model/picked_attachment.dart';
import '../model/remote_image_file.dart';
import '../model/remote_image_folder.dart';

/// Write-only HTTP client for the external File Manager API.
/// Auth and GET endpoints are intentionally omitted because authentication uses
/// [MyApiUrl.storageToken] and stored metadata lives in Firestore.
class RemoteImageApiClient {
  RemoteImageApiClient({
    Dio? dio,
    String? baseUrl,
    String? apiVersion,
    String? token,
  }) : _baseUrl = _normalizeBase(baseUrl ?? MyApiUrl.imageStorageBaseUrl),
       _apiVersion = _normalizeSegment(
         apiVersion ?? MyApiUrl.imageStorageVersion,
       ),
       _token = token ?? MyApiUrl.storageToken,
       _dio =
           dio ??
           Dio(
             BaseOptions(
               connectTimeout: const Duration(seconds: 20),
               sendTimeout: const Duration(seconds: 60),
               receiveTimeout: const Duration(seconds: 30),
             ),
           );

  static const int maxFilesPerRequest = 20;
  static const int maxFileBytes = 10 * 1024 * 1024;
  static const Set<String> allowedExtensions = {
    'jpg',
    'jpeg',
    'png',
    'gif',
    'webp',
    'heic',
    'heif',
  };

  final Dio _dio;
  final String _baseUrl, _apiVersion, _token;

  String get hostBaseUrl => _baseUrl;

  String _endpoint(String path) {
    final cleanPath = path.replaceFirst(RegExp(r'^/+'), '');
    return _apiVersion.isEmpty
        ? '$_baseUrl/$cleanPath'
        : '$_baseUrl/$_apiVersion/$cleanPath';
  }

  Options _options({bool multipart = false}) => Options(
    headers: {
      'Accept': 'application/json',
      'Authorization': 'Bearer $_token',
      if (!multipart) 'Content-Type': 'application/json',
    },
  );

  static String _normalizeBase(String value) =>
      value.trim().replaceFirst(RegExp(r'/+$'), '');

  static String _normalizeSegment(String value) =>
      value.trim().replaceAll(RegExp(r'^/+|/+$'), '');

  static String _validateName(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty ||
        trimmed.length > 255 ||
        trimmed.contains('/') ||
        trimmed.contains(r'\')) {
      throw const ImageStorageException(ImageStorageErrorCode.invalidFolderName);
    }
    return trimmed;
  }

  static String _extensionOf(PickedAttachment attachment) {
    final name = attachment.name.trim();
    final dot = name.lastIndexOf('.');
    if (dot != -1 && dot + 1 < name.length) {
      return name.substring(dot + 1).toLowerCase();
    }
    final mime = attachment.file.mimeType?.toLowerCase() ?? '';
    if (mime.contains('/')) return mime.split('/').last;
    return '';
  }

  static void _validateAttachment(PickedAttachment attachment) {
    if (attachment.size > maxFileBytes) {
      throw const ImageStorageException(ImageStorageErrorCode.fileTooLarge);
    }
    final ext = _extensionOf(attachment);
    if (!allowedExtensions.contains(ext)) {
      throw const ImageStorageException(ImageStorageErrorCode.invalidFileType);
    }
  }

  Future<MultipartFile> _toMultipart(PickedAttachment attachment) async {
    _validateAttachment(attachment);
    final bytes = await attachment.file.readAsBytes();
    if (bytes.length > maxFileBytes) {
      throw const ImageStorageException(ImageStorageErrorCode.fileTooLarge);
    }
    final ext = _extensionOf(attachment);
    final subtype = ext == 'jpg' ? 'jpeg' : ext;
    return MultipartFile.fromBytes(
      bytes,
      filename: attachment.name,
      contentType: DioMediaType('image', subtype),
    );
  }

  Future<RemoteImageFolder> createFolder({
    required String name,
    int? parentId,
  }) async {
    final cleanName = _validateName(name);
    return _guard(() async {
      final response = await _dio.post<dynamic>(
        _endpoint('folders'),
        data: <String, dynamic>{
          'name': cleanName,
          'parent_id': ?parentId,
        },
        options: _options(),
      );
      return RemoteImageFolder.fromMap(_dataMap(response));
    });
  }

  Future<RemoteImageFolder> updateFolder({
    required int folderId,
    String? name,
    int? parentId,
    bool moveToRoot = false,
  }) async {
    final body = <String, dynamic>{};
    if (name != null) body['name'] = _validateName(name);
    if (moveToRoot) {
      body['parent_id'] = null;
    } else if (parentId != null) {
      body['parent_id'] = parentId;
    }
    if (body.isEmpty) {
      throw const ImageStorageException(ImageStorageErrorCode.validation);
    }
    return _guard(() async {
      final response = await _dio.patch<dynamic>(
        _endpoint('folders/$folderId'),
        data: body,
        options: _options(),
      );
      return RemoteImageFolder.fromMap(_dataMap(response));
    });
  }

  Future<void> deleteFolder(int folderId) => _guard(() async {
    await _dio.delete<dynamic>(
      _endpoint('folders/$folderId'),
      options: _options(),
    );
  });

  Future<List<RemoteImageFile>> uploadFiles({
    required List<PickedAttachment> files,
    int? folderId,
    ProgressCallback? onSendProgress,
  }) async {
    if (files.isEmpty) {
      throw const ImageStorageException(ImageStorageErrorCode.emptySelection);
    }
    if (files.length > maxFilesPerRequest) {
      throw const ImageStorageException(ImageStorageErrorCode.tooManyFiles);
    }
    final form = FormData();
    if (folderId != null) {
      form.fields.add(MapEntry('folder_id', '$folderId'));
    }
    for (final file in files) {
      form.files.add(MapEntry('files[]', await _toMultipart(file)));
    }
    return _guard(() async {
      final response = await _dio.post<dynamic>(
        _endpoint('files'),
        data: form,
        options: _options(multipart: true),
        onSendProgress: onSendProgress,
      );
      return _dataList(response).map(RemoteImageFile.fromMap).toList();
    });
  }

  Future<RemoteImageFile> updateFile({
    required int fileId,
    String? name,
    int? folderId,
    bool moveToRoot = false,
  }) async {
    final body = <String, dynamic>{};
    if (name != null) body['name'] = _validateName(name);
    if (moveToRoot) {
      body['folder_id'] = null;
    } else if (folderId != null) {
      body['folder_id'] = folderId;
    }
    if (body.isEmpty) {
      throw const ImageStorageException(ImageStorageErrorCode.validation);
    }
    return _guard(() async {
      final response = await _dio.patch<dynamic>(
        _endpoint('files/$fileId'),
        data: body,
        options: _options(),
      );
      return RemoteImageFile.fromMap(_dataMap(response));
    });
  }

  Future<RemoteImageFile> replaceFile({
    required int fileId,
    required PickedAttachment file,
    String? name,
    int? folderId,
    bool moveToRoot = false,
    ProgressCallback? onSendProgress,
  }) async {
    final form = FormData();
    form.fields.add(const MapEntry('_method', 'PATCH'));
    if (name != null) form.fields.add(MapEntry('name', _validateName(name)));
    if (moveToRoot) {
      form.fields.add(const MapEntry('folder_id', ''));
    } else if (folderId != null) {
      form.fields.add(MapEntry('folder_id', '$folderId'));
    }
    form.files.add(MapEntry('file', await _toMultipart(file)));
    return _guard(() async {
      final response = await _dio.post<dynamic>(
        _endpoint('files/$fileId'),
        data: form,
        options: _options(multipart: true),
        onSendProgress: onSendProgress,
      );
      return RemoteImageFile.fromMap(_dataMap(response));
    });
  }

  Future<void> deleteFile(int fileId) => _guard(() async {
    await _dio.delete<dynamic>(
      _endpoint('files/$fileId'),
      options: _options(),
    );
  });

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on ImageStorageException {
      rethrow;
    } on DioException catch (error) {
      throw _mapDioError(error);
    } catch (_) {
      throw const ImageStorageException(ImageStorageErrorCode.server);
    }
  }

  Map<String, dynamic> _dataMap(Response<dynamic> response) {
    final body = response.data;
    if (body is Map<String, dynamic>) {
      final inner = body['data'];
      if (inner is Map<String, dynamic>) return inner;
      if (inner is Map) return Map<String, dynamic>.from(inner);
      return body;
    }
    if (body is Map && body['data'] is Map) {
      return Map<String, dynamic>.from(body['data'] as Map);
    }
    throw const ImageStorageException(ImageStorageErrorCode.invalidResponse);
  }

  List<Map<String, dynamic>> _dataList(Response<dynamic> response) {
    final body = response.data;
    final rawList = body is Map ? body['data'] : body;
    if (rawList is! List) {
      throw const ImageStorageException(ImageStorageErrorCode.invalidResponse);
    }
    return rawList
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  ImageStorageException _mapDioError(DioException error) {
    final status = error.response?.statusCode;
    final raw = error.response?.data;
    String? message;
    final fieldErrors = <String, List<String>>{};
    if (raw is Map) {
      if (raw['message'] is String) message = raw['message'] as String;
      if (raw['errors'] is Map) {
        for (final entry in (raw['errors'] as Map).entries) {
          if (entry.value is List) {
            fieldErrors['${entry.key}'] = [
              for (final item in entry.value as List) '$item',
            ];
          }
        }
      }
    }
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return ImageStorageException(
        ImageStorageErrorCode.network,
        statusCode: status,
        serverMessage: message,
      );
    }
    return switch (status) {
      401 => ImageStorageException(
        ImageStorageErrorCode.unauthorized,
        statusCode: status,
        serverMessage: message,
      ),
      404 => ImageStorageException(
        ImageStorageErrorCode.notFound,
        statusCode: status,
        serverMessage: message,
      ),
      422 => ImageStorageException(
        ImageStorageErrorCode.validation,
        statusCode: status,
        serverMessage: message,
        fieldErrors: fieldErrors,
      ),
      429 => ImageStorageException(
        ImageStorageErrorCode.rateLimited,
        statusCode: status,
        serverMessage: message,
      ),
      _ => ImageStorageException(
        ImageStorageErrorCode.server,
        statusCode: status,
        serverMessage: message,
      ),
    };
  }
}
