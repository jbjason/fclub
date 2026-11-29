class RemoteImageFile {
  const RemoteImageFile({
    required this.id,
    required this.name,
    required this.path,
    required this.url,
    required this.mimeType,
    required this.size,
    this.folderId,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final String name;
  final int? folderId;
  final String path;
  final String url;
  final String mimeType;
  final int size;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String resolveUrl(String baseUrl) {
    if (path.trim().isEmpty) return url;
    final cleanBase = baseUrl.replaceFirst(RegExp(r'/+$'), '');
    final cleanPath = path.replaceFirst(RegExp(r'^/+'), '');
    if (url.trim().isNotEmpty) return url;
    return '$cleanBase/storage/$cleanPath';
  }

  factory RemoteImageFile.fromMap(Map<String, dynamic> map) {
    final rawId = map['id'];
    final rawFolder = map['folder_id'];
    final rawSize = map['size'];
    return RemoteImageFile(
      id: rawId is int ? rawId : int.parse('$rawId'),
      name: map['name'] is String ? map['name'] as String : '',
      folderId: rawFolder is int
          ? rawFolder
          : (rawFolder == null ? null : int.tryParse('$rawFolder')),
      path: map['path'] is String ? map['path'] as String : '',
      url: map['url'] is String ? map['url'] as String : '',
      mimeType: map['mime_type'] is String ? map['mime_type'] as String : '',
      size: rawSize is int ? rawSize : (int.tryParse('$rawSize') ?? 0),
      createdAt: map['created_at'] is String
          ? DateTime.tryParse(map['created_at'] as String)?.toUtc()
          : null,
      updatedAt: map['updated_at'] is String
          ? DateTime.tryParse(map['updated_at'] as String)?.toUtc()
          : null,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'folderId': folderId,
    'path': path,
    'url': url,
    'mimeType': mimeType,
    'size': size,
    if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
  };
}
