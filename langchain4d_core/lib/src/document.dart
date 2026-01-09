/// 文档数据结构
class Document {
  /// 文档内容
  final String content;

  /// 文档元数据
  final Map<String, dynamic> metadata;

  /// 文档 ID（可选）
  final String? id;

  /// 创建文档
  const Document({
    required this.content,
    this.metadata = const {},
    this.id,
  });

  /// 从 JSON 创建文档
  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      content: json['content'] as String,
      metadata: json['metadata'] as Map<String, dynamic>? ?? {},
      id: json['id'] as String?,
    );
  }

  /// 转换为 JSON
  Map<String, dynamic> toJson() {
    return {
      'content': content,
      'metadata': metadata,
      if (id != null) 'id': id,
    };
  }

  @override
  String toString() => 'Document(id: $id, content: ${content.substring(0, content.length > 50 ? 50 : content.length)}...)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Document &&
          runtimeType == other.runtimeType &&
          content == other.content &&
          _mapEquals(metadata, other.metadata) &&
          id == other.id;

  @override
  int get hashCode => content.hashCode ^ metadata.hashCode ^ (id?.hashCode ?? 0);

  bool _mapEquals(Map<String, dynamic> a, Map<String, dynamic> b) {
    if (a.length != b.length) return false;
    for (final key in a.keys) {
      if (a[key] != b[key]) return false;
    }
    return true;
  }
}
