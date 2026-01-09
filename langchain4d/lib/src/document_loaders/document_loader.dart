import 'package:langchain4d_core/langchain4d_core.dart';

/// 文档加载器抽象接口
abstract class DocumentLoader {
  /// 加载文档
  Future<List<Document>> load();

  /// 延迟加载（流式）
  Stream<Document> loadStream();
}
