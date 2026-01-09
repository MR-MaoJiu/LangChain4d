import '../embedding.dart';

/// 嵌入模型抽象接口
abstract class EmbeddingModel {
  /// 模型名称
  String get modelName;

  /// 嵌入维度
  int get dimension;

  /// 生成单个文本的嵌入向量
  Future<Embedding> embed(String text);

  /// 批量生成嵌入向量
  Future<List<Embedding>> embedBatch(List<String> texts);

  /// 生成文档的嵌入向量
  Future<Embedding> embedDocument(String document) => embed(document);

  /// 批量生成文档的嵌入向量
  Future<List<Embedding>> embedDocuments(List<String> documents) =>
      embedBatch(documents);
}
