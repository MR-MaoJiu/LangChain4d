import 'dart:io';
import 'dart:convert';
import 'package:langchain4d_core/langchain4d_core.dart';

/// 文件向量存储（基于 JSON 文件）
class FileVectorStore implements VectorStore {
  /// 文件路径
  final String filePath;

  /// 存储的向量数据
  final Map<String, _StoredVectorData> _vectors = {};

  /// 创建文件向量存储
  FileVectorStore({required this.filePath}) {
    _loadFromFile();
  }

  /// 从文件加载
  Future<void> _loadFromFile() async {
    final file = File(filePath);
    if (await file.exists()) {
      try {
        final content = await file.readAsString();
        if (content.trim().isEmpty) return;
        
        final data = jsonDecode(content) as Map<String, dynamic>;
        final vectorsData = data['vectors'] as Map<String, dynamic>?;
        
        if (vectorsData != null) {
          for (final entry in vectorsData.entries) {
            final vectorData = entry.value as Map<String, dynamic>;
            _vectors[entry.key] = _StoredVectorData.fromJson(vectorData);
          }
        }
      } catch (e) {
        // 文件格式错误，忽略并创建新文件
        print('Warning: Failed to load vector store from file: $e');
      }
    }
  }

  /// 保存到文件
  Future<void> _saveToFile() async {
    final file = File(filePath);
    
    // 确保目录存在
    final directory = file.parent;
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    
    final data = <String, dynamic>{
      'vectors': <String, dynamic>{},
    };
    
    for (final entry in _vectors.entries) {
      data['vectors']![entry.key] = entry.value.toJson();
    }
    
    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert(data),
    );
  }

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
      _vectors[id] = _StoredVectorData(
        document: documents[i],
        embedding: embeddings[i],
      );
      ids.add(id);
    }
    await _saveToFile();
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
      final metadata = metadatas != null && metadatas.containsKey(entry.key)
          ? metadatas[entry.key] as Map<String, dynamic>
          : <String, dynamic>{};
      return Document(
        content: entry.value,
        metadata: metadata,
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
    await _saveToFile();
  }

  @override
  Future<void> clear() async {
    _vectors.clear();
    await _saveToFile();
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
        DateTime.now().microsecondsSinceEpoch.toString().substring(10);
  }
}

/// 存储的向量数据
class _StoredVectorData {
  final Document document;
  final Embedding embedding;

  _StoredVectorData({
    required this.document,
    required this.embedding,
  });

  /// 从 JSON 创建
  factory _StoredVectorData.fromJson(Map<String, dynamic> json) {
    return _StoredVectorData(
      document: Document.fromJson(json['document'] as Map<String, dynamic>),
      embedding: Embedding.fromJson(json['embedding'] as Map<String, dynamic>),
    );
  }

  /// 转换为 JSON
  Map<String, dynamic> toJson() {
    return {
      'document': document.toJson(),
      'embedding': embedding.toJson(),
    };
  }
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
