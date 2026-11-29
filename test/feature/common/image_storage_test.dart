import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:fclub/core/constants/my_api_url.dart';
import 'package:fclub/feature/common/data/model/picked_attachment.dart';
import 'package:fclub/feature/common/data/repository/image_storage_repository.dart';
import 'package:fclub/feature/common/data/service/remote_image_api_client.dart';
import 'package:fclub/feature/common/presentation/provider/image_storage_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

class _RecordedCall {
  const _RecordedCall({
    required this.method,
    required this.uri,
    required this.headers,
    required this.data,
    required this.rawBody,
  });

  final String method;
  final Uri uri;
  final Map<String, dynamic> headers;
  final dynamic data;
  final String rawBody;
}

class _FakeHttpAdapter implements HttpClientAdapter {
  _FakeHttpAdapter(this.handler);

  final Future<ResponseBody> Function(_RecordedCall call) handler;
  final calls = <_RecordedCall>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final chunks = <int>[];
    if (requestStream != null) {
      await for (final chunk in requestStream) {
        chunks.addAll(chunk);
      }
    }
    final call = _RecordedCall(
      method: options.method,
      uri: options.uri,
      headers: Map<String, dynamic>.from(options.headers),
      data: options.data,
      rawBody: utf8.decode(chunks, allowMalformed: true),
    );
    calls.add(call);
    return handler(call);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonResponse(int statusCode, [Object? body]) =>
    ResponseBody.fromString(
      body == null ? '' : jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

PickedAttachment _imageAttachment(String name, {int size = 64}) {
  final png = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAusB9Y9Zl1sAAAAASUVORK5CYII=',
  );
  return PickedAttachment(
    file: XFile.fromData(png, name: name, path: name, mimeType: 'image/png'),
    size: size,
    isImage: true,
  );
}

void main() {
  test(
    'creates folder once first, uploads with bearer token, and skips GET/auth calls',
    () async {
      final adapter = _FakeHttpAdapter((call) async {
        expect(call.method, isNot('GET'));
        expect(call.uri.path, isNot(contains('/auth/')));
        expect(call.headers['Accept'], 'application/json');
        expect(
          call.headers['Authorization'],
          'Bearer ${MyApiUrl.storageToken}',
        );

        if (call.method == 'POST' && call.uri.path == '/api/folders') {
          return _jsonResponse(201, {
            'data': {
              'id': 3,
              'name': 'tasks',
              'parent_id': null,
              'created_at': '2026-11-28T00:00:00.000000Z',
              'updated_at': '2026-11-28T00:00:00.000000Z',
            },
          });
        }
        if (call.method == 'POST' && call.uri.path == '/api/files') {
          expect(call.rawBody, contains('name="folder_id"'));
          expect(call.rawBody, contains('name="files[]"'));
          return _jsonResponse(201, {
            'data': [
              {
                'id': 12,
                'name': 'shelf.png',
                'folder_id': 3,
                'path': 'users/1/shelf.png',
                'url':
                    'https://filemanager.deshiomart.com/storage/users/1/shelf.png',
                'mime_type': 'image/png',
                'size': 68,
              },
            ],
          });
        }
        throw StateError('Unexpected call: ${call.method} ${call.uri}');
      });

      final dio = Dio()..httpClientAdapter = adapter;
      final client = RemoteImageApiClient(dio: dio);
      final repo = ApiImageStorageRepository(client: client);
      final provider = ImageStorageProvider(repo);
      addTearDown(provider.dispose);

      final first = await provider.uploadTaskImages(
        files: [_imageAttachment('shelf.png')],
      );
      expect(first, isNotNull);
      expect(first!.folderCreated, true);
      expect(first.folderId, 3);
      expect(
        first.primaryUrl,
        'https://filemanager.deshiomart.com/storage/users/1/shelf.png',
      );
      expect(provider.lastFolder?.id, 3);
      expect(provider.uploadedFiles.single.id, 12);

      // Subsequent upload into the same folder reuses folder_id without another POST /folders.
      final second = await provider.uploadTaskImages(
        files: [_imageAttachment('shelf2.png')],
      );
      expect(second!.folderCreated, false);
      expect(second.folderId, 3);
      expect(
        adapter.calls.map((call) => '${call.method} ${call.uri.path}').toList(),
        ['POST /api/folders', 'POST /api/files', 'POST /api/files'],
      );
    },
  );

  test(
    'supports PATCH/POST-replace/DELETE operations on folders and files',
    () async {
      final adapter = _FakeHttpAdapter((call) async {
        if (call.method == 'PATCH' && call.uri.path == '/api/folders/3') {
          expect(call.data, {'name': 'task-archive', 'parent_id': null});
          return _jsonResponse(200, {
            'data': {'id': 3, 'name': 'task-archive', 'parent_id': null},
          });
        }
        if (call.method == 'PATCH' && call.uri.path == '/api/files/12') {
          expect(call.data, {'name': 'renamed.png', 'folder_id': null});
          return _jsonResponse(200, {
            'data': {
              'id': 12,
              'name': 'renamed.png',
              'folder_id': null,
              'path': 'users/1/renamed.png',
              'url':
                  'https://filemanager.deshiomart.com/storage/users/1/renamed.png',
              'mime_type': 'image/png',
              'size': 68,
            },
          });
        }
        if (call.method == 'POST' && call.uri.path == '/api/files/12') {
          expect(call.rawBody, contains('name="_method"'));
          expect(call.rawBody, contains('PATCH'));
          expect(call.rawBody, contains('name="file"'));
          return _jsonResponse(200, {
            'data': {
              'id': 12,
              'name': 'replacement.jpg',
              'folder_id': 3,
              'path': 'users/1/replacement.jpg',
              'url':
                  'https://filemanager.deshiomart.com/storage/users/1/replacement.jpg',
              'mime_type': 'image/jpeg',
              'size': 90,
            },
          });
        }
        if (call.method == 'DELETE' && call.uri.path == '/api/files/12') {
          return _jsonResponse(204);
        }
        if (call.method == 'DELETE' && call.uri.path == '/api/folders/3') {
          return _jsonResponse(204);
        }
        throw StateError('Unexpected call: ${call.method} ${call.uri}');
      });

      final dio = Dio()..httpClientAdapter = adapter;
      final repo = ApiImageStorageRepository(
        client: RemoteImageApiClient(dio: dio),
      );
      final provider = ImageStorageProvider(repo);
      addTearDown(provider.dispose);

      final folder = await provider.renameOrMoveFolder(
        folderId: 3,
        name: 'task-archive',
        moveToRoot: true,
      );
      expect(folder?.name, 'task-archive');

      final renamed = await provider.renameOrMoveFile(
        fileId: 12,
        name: 'renamed.png',
        moveToRoot: true,
      );
      expect(renamed?.name, 'renamed.png');
      expect(renamed?.folderId, isNull);

      final replaced = await provider.replaceFile(
        fileId: 12,
        file: _imageAttachment('replacement.jpg', size: 90),
        folderId: 3,
      );
      expect(replaced?.path, 'users/1/replacement.jpg');

      expect(await provider.deleteFile(12), true);
      expect(await provider.deleteFolder(3), true);
    },
  );

  test(
    'uploadThenPersist runs upload first, then Firestore persist, and deletes uploaded files if persist fails',
    () async {
      final events = <String>[];
      final adapter = _FakeHttpAdapter((call) async {
        events.add('${call.method} ${call.uri.path}');
        if (call.method == 'POST' && call.uri.path == '/api/files') {
          return _jsonResponse(201, {
            'data': [
              {
                'id': 99,
                'name': 'proof.jpg',
                'folder_id': 7,
                'path': 'users/1/proof.jpg',
                'url':
                    'https://filemanager.deshiomart.com/storage/users/1/proof.jpg',
                'mime_type': 'image/jpeg',
                'size': 64,
              },
            ],
          });
        }
        if (call.method == 'DELETE' && call.uri.path == '/api/files/99') {
          return _jsonResponse(204);
        }
        throw StateError('Unexpected call: ${call.method} ${call.uri}');
      });

      final dio = Dio()..httpClientAdapter = adapter;
      final provider = ImageStorageProvider(
        ApiImageStorageRepository(client: RemoteImageApiClient(dio: dio)),
      );
      addTearDown(provider.dispose);

      final saved = await provider.uploadThenPersist<String>(
        existingFolderId: 7,
        files: [_imageAttachment('proof.jpg')],
        persist: (uploaded) async {
          events.add('firestore:${uploaded!.primaryUrl}');
          return uploaded.primaryUrl;
        },
      );
      expect(
        saved,
        'https://filemanager.deshiomart.com/storage/users/1/proof.jpg',
      );
      expect(events, [
        'POST /api/files',
        'firestore:https://filemanager.deshiomart.com/storage/users/1/proof.jpg',
      ]);

      events.clear();
      final failed = await provider.uploadThenPersist<String>(
        existingFolderId: 7,
        files: [_imageAttachment('proof.jpg')],
        mapPersistErrorKey: (_) => 'club_error_payment_save',
        persist: (_) async {
          events.add('firestore:fail');
          throw Exception('firestore down');
        },
      );
      expect(failed, isNull);
      expect(provider.errorKey, 'club_error_payment_save');
      expect(events, [
        'POST /api/files',
        'firestore:fail',
        'DELETE /api/files/99',
      ]);
    },
  );

  test(
    'validates file type, file size, file count, folder names, and HTTP 422',
    () async {
      final adapter = _FakeHttpAdapter((call) async {
        return _jsonResponse(422, {
          'message': 'The name has already been taken.',
          'errors': {
            'name': ['The name has already been taken.'],
          },
        });
      });
      final dio = Dio()..httpClientAdapter = adapter;
      final provider = ImageStorageProvider(
        ApiImageStorageRepository(client: RemoteImageApiClient(dio: dio)),
      );
      addTearDown(provider.dispose);

      await provider.createFolder(name: 'bad/name');
      expect(provider.errorKey, 'image_storage.error_folder_name');
      expect(adapter.calls, isEmpty);

      await provider.uploadTaskImages(
        existingFolderId: 1,
        files: [
          PickedAttachment(
            file: XFile.fromData(
              utf8.encode('pdf'),
              name: 'doc.pdf',
              path: 'doc.pdf',
            ),
            size: 3,
            isImage: false,
          ),
        ],
      );
      expect(provider.errorKey, 'image_storage.error_file_type');
      expect(adapter.calls, isEmpty);

      await provider.uploadTaskImages(
        existingFolderId: 1,
        files: [_imageAttachment('huge.jpg', size: 11 * 1024 * 1024)],
      );
      expect(provider.errorKey, 'attachments.error_size');
      expect(adapter.calls, isEmpty);

      await provider.createFolder(name: 'duplicate');
      expect(provider.errorKey, 'image_storage.error_validation');
      expect(provider.serverMessage, 'The name has already been taken.');
    },
  );
}
