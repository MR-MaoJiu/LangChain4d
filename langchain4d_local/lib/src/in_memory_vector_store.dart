import 'package:langchain4d_core/langchain4d_core.dart';
import 'dart:math' as math;

/// 内存向量存储
class InMemoryVectorStore implements VectorStore {
  /// 存储的向量数据
  final Map<String, _VectorData> _vectors = {};

  /// 添加文档和嵌入向量
  @override
  Future<List<String>> addDocuments({
    required List<Document> documents,
    required List<Embedding> embeddings,
  }) async {
    if (documents.length != embeddings.length) {
      throw ArgumentError('Documents and embeddings must have the same length');
    }

    final ids = <String>[];
    for (int i = 0; i < documents.length; i++) {
      final id = documents[i].id ?? _generateId();
      _vectors[id] = _VectorData(
        document: documents[i],
        embedding: embeddings[i],
      );
      ids.add(id);
    }
    return ids;
  }

  @override
  Future<List<String>> addTexts({
    required List<String> texts,
    required List<Embedding> embeddings,
    Map<String, dynamic>? metadatas,
  }) async {
    if (texts.length != embeddings.length) {
      throw ArgumentError('Texts and embeddings must have the same length');
    }

    final documents = texts.asMap().entries.map((entry) {
      return Document(
        content: entry.value,
        metadata: metadatas?[entry.key] ?? {},
      );
    }).toList();

    return addDocuments(
      documents: documents,
      embeddings: embeddings,
    );
  }

  @override
  Future<List<VectorStoreResult>> similaritySearch({
    required Embedding queryEmbedding,
    int k = 4,
    Map<String, dynamic>? filter,
  }) async {
    return similaritySearchWithScore(
      queryEmbedding: queryEmbedding,
      k: k,
      filter: filter,
    );
  }

  @override
  Future<List<VectorStoreResult>> similaritySearchWithScore({
    required Embedding queryEmbedding,
    int k = 4,
    Map<String, dynamic>? filter,
    double? scoreThreshold,
  }) async {
    final results = <_ScoredResult>[];

    for (final entry in _vectors.entries) {
      final data = entry.value;
      if (_matchesFilter(data.document.metadata, filter)) {
        final score = queryEmbedding.cosineSimilarity(data.embedding);
        if (scoreThreshold == null || score >= scoreThreshold) {
          results.add(_ScoredResult(
            document: data.document,
            score: score,
          ));
        }
      }
    }

    // 按分数降序排序
    results.sort((a, b) => b.score.compareTo(a.score));

    // 返回前 k 个结果
    return results
        .take(k)
        .map((r) => VectorStoreResult(
              document: r.document,
              score: r.score,
            ))
        .toList();
  }

  @override
  Future<void> delete({
    List<String>? ids,
    Map<String, dynamic>? filter,
  }) async {
    if (ids != null) {
      for (final id in ids) {
        _vectors.remove(id);
      }
    } else if (filter != null) {
      final toDelete = <String>[];
      for (final entry in _vectors.entries) {
        if (_matchesFilter(entry.value.document.metadata, filter)) {
          toDelete.add(entry.key);
        }
      }
      for (final id in toDelete) {
        _vectors.remove(id);
      }
    } else {
      _vectors.clear();
    }
  }

  @override
  Future<void> clear() async {
    _vectors.clear();
  }

  /// 检查元数据是否匹配过滤器
  bool _matchesFilter(
    Map<String, dynamic> metadata,
    Map<String, dynamic>? filter,
  ) {
    if (filter == null || filter.isEmpty) return true;
    for (final entry in filter.entries) {
      if (metadata[entry.key] != entry.value) {
        return false;
      }
    }
    return true;
  }

  /// 生成 ID
  String _generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString() +
        math.Random().nextInt(1000).toString();
  }
}

/// 向量数据
class _VectorData {
  final Document document;
  final Embedding embedding;

  _VectorData({
    required this.document,
    required this.embedding,
  });
}

/// 带分数的结果
class _ScoredResult {
  final Document document;
  final double score;

  _ScoredResult({
    required this.document,
    required this.score,
  });
}
