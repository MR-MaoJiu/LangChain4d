import 'package:http/http.dart' as http;
import 'package:langchain4d_core/langchain4d_core.dart';
import 'openai_client.dart';
import 'models/openai_models.dart';

/// OpenAI 嵌入模型实现
class OpenAIEmbeddingModel implements EmbeddingModel {
  /// 客户端
  final OpenAIClient client;

  /// 模型名称
  @override
  final String modelName;

  /// 嵌入维度
  @override
  final int dimension;

  /// 创建 OpenAI 嵌入模型
  OpenAIEmbeddingModel({
    required String apiKey,
    this.modelName = OpenAIModels.textEmbedding3Small,
    String? baseUrl,
    http.Client? httpClient,
    this.dimension = 1536, // text-embedding-3-small 默认维度
  }) : client = OpenAIClient(
          apiKey: apiKey,
          baseUrl: baseUrl ?? 'https://api.openai.com/v1',
          client: httpClient,
        );

  @override
  Future<Embedding> embed(String text) async {
    final results = await embedBatch([text]);
    return results.first;
  }

  @override
  Future<List<Embedding>> embedBatch(List<String> texts) async {
    final body = <String, dynamic>{
      'model': modelName,
      'input': texts,
    };

    final response = await client.embeddings(body);
    final data = response['data'] as List;

    return data.map((item) {
      final itemMap = item as Map<String, dynamic>;
      final values = (itemMap['embedding'] as List)
          .map((e) => (e as num).toDouble())
          .toList();
      return Embedding(values: values);
    }).toList();
  }

  @override
  Future<Embedding> embedDocument(String document) => embed(document);

  @override
  Future<List<Embedding>> embedDocuments(List<String> documents) =>
      embedBatch(documents);
}
