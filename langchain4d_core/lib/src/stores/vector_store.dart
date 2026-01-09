import '../document.dart';
import '../embedding.dart';
import '../exceptions/langchain_exception.dart';

/// 向量存储结果
class VectorStoreResult {
  /// 文档
  final Document document;

  /// 相似度分数
  final double score;

  /// 元数据
  final Map<String, dynamic> metadata;

  const VectorStoreResult({
    required this.document,
    required this.score,
    this.metadata = const {},
  });

  @override
  String toString() => 'VectorStoreResult(score: $score, doc: ${document.id})';
}

/// 向量存储抽象接口
abstract class VectorStore {
  /// 添加文档和嵌入向量
  Future<List<String>> addDocuments({
    required List<Document> documents,
    required List<Embedding> embeddings,
  });

  /// 添加文本和嵌入向量
  Future<List<String>> addTexts({
    required List<String> texts,
    required List<Embedding> embeddings,
    Map<String, dynamic>? metadatas,
  });

  /// 相似度搜索
  Future<List<VectorStoreResult>> similaritySearch({
    required Embedding queryEmbedding,
    int k = 4,
    Map<String, dynamic>? filter,
  });

  /// 相似度搜索（带分数）
  Future<List<VectorStoreResult>> similaritySearchWithScore({
    required Embedding queryEmbedding,
    int k = 4,
    Map<String, dynamic>? filter,
    double? scoreThreshold,
  });

  /// 按 ID 删除
  Future<void> delete({List<String>? ids, Map<String, dynamic>? filter});

  /// 清空存储
  Future<void> clear();
}
