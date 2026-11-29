class RemoteImageFolder {
  const RemoteImageFolder({
    required this.id,
    required this.name,
    this.parentId,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final String name;
  final int? parentId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory RemoteImageFolder.fromMap(Map<String, dynamic> map) {
    final rawId = map['id'];
    final rawParent = map['parent_id'];
    return RemoteImageFolder(
      id: rawId is int ? rawId : int.parse('$rawId'),
      name: map['name'] is String ? map['name'] as String : '',
      parentId: rawParent is int
          ? rawParent
          : (rawParent == null ? null : int.tryParse('$rawParent')),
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
    'parentId': parentId,
    if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
  };
}
