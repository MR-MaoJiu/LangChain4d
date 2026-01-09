import 'package:http/http.dart' as http;
import 'package:langchain4d_core/langchain4d_core.dart';
import 'ollama_client.dart';

/// Ollama 嵌入模型实现
class OllamaEmbeddingModel implements EmbeddingModel {
  /// 客户端
  final OllamaClient client;

  /// 模型名称
  @override
  final String modelName;

  /// 嵌入维度（Ollama 返回的维度）
  @override
  int dimension;

  /// 创建 Ollama 嵌入模型
  OllamaEmbeddingModel({
    required String baseUrl,
    required this.modelName,
    http.Client? httpClient,
    this.dimension = 768, // 默认维度，实际会从响应中获取
  }) : client = OllamaClient(
          baseUrl: baseUrl,
          client: httpClient,
        );

  @override
  Future<Embedding> embed(String text) async {
    final results = await embedBatch([text]);
    return results.first;
  }

  @override
  Future<List<Embedding>> embedBatch(List<String> texts) async {
    final results = <Embedding>[];
    
    // Ollama 不支持批量嵌入，需要逐个处理
    for (final text in texts) {
      final body = <String, dynamic>{
        'model': modelName,
        'prompt': text,
      };

      final response = await client.embeddings(body);
      final embedding = response['embedding'] as List?;
      
      if (embedding == null || embedding.isEmpty) {
        throw APIException('No embedding returned from Ollama');
      }
      
      // 更新维度（从第一个响应中获取）
      if (dimension == 768 && embedding.isNotEmpty) {
        dimension = embedding.length;
      }

      final values = embedding
          .map((e) => (e as num).toDouble())
          .toList();
      
      results.add(Embedding(values: values));
    }

    return results;
  }

  @override
  Future<Embedding> embedDocument(String document) => embed(document);

  @override
  Future<List<Embedding>> embedDocuments(List<String> documents) =>
      embedBatch(documents);
}
