enum ImageStorageErrorCode {
  unauthorized,
  notFound,
  validation,
  rateLimited,
  invalidFileType,
  fileTooLarge,
  tooManyFiles,
  emptySelection,
  invalidFolderName,
  invalidResponse,
  network,
  server,
}

class ImageStorageException implements Exception {
  const ImageStorageException(
    this.code, {
    this.statusCode,
    this.serverMessage,
    this.fieldErrors = const {},
  });

  final ImageStorageErrorCode code;
  final int? statusCode;
  final String? serverMessage;
  final Map<String, List<String>> fieldErrors;

  String get l10nKey => switch (code) {
    ImageStorageErrorCode.unauthorized => 'image_storage.error_unauthorized',
    ImageStorageErrorCode.notFound => 'image_storage.error_not_found',
    ImageStorageErrorCode.validation => 'image_storage.error_validation',
    ImageStorageErrorCode.rateLimited => 'image_storage.error_rate_limited',
    ImageStorageErrorCode.invalidFileType => 'image_storage.error_file_type',
    ImageStorageErrorCode.fileTooLarge => 'attachments.error_size',
    ImageStorageErrorCode.tooManyFiles => 'image_storage.error_max_files',
    ImageStorageErrorCode.emptySelection => 'image_storage.error_empty',
    ImageStorageErrorCode.invalidFolderName => 'image_storage.error_folder_name',
    ImageStorageErrorCode.invalidResponse => 'image_storage.error_server',
    ImageStorageErrorCode.network => 'image_storage.error_network',
    ImageStorageErrorCode.server => 'image_storage.error_server',
  };

  @override
  String toString() =>
      'ImageStorageException($code, status=$statusCode, message=$serverMessage)';
}

String imageStorageErrorKey(Object error) {
  if (error is ImageStorageException) return error.l10nKey;
  return 'image_storage.error_network';
}
