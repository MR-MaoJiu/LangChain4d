import 'package:langchain4d_core/langchain4d_core.dart';

/// 文本分割器抽象接口
abstract class TextSplitter {
  /// 块大小
  final int chunkSize;

  /// 块重叠大小
  final int chunkOverlap;

  /// 创建文本分割器
  const TextSplitter({
    this.chunkSize = 1000,
    this.chunkOverlap = 200,
  });

  /// 分割文本
  List<String> splitText(String text);

  /// 分割文档
  List<Document> splitDocuments(List<Document> documents) {
    final texts = <String>[];
    final metadatas = <Map<String, dynamic>>[];

    for (final doc in documents) {
      final chunks = splitText(doc.content);
      texts.addAll(chunks);
      for (int i = 0; i < chunks.length; i++) {
        metadatas.add({
          ...doc.metadata,
          'chunk_index': i,
        });
      }
    }

    return List.generate(texts.length, (i) {
      return Document(
        content: texts[i],
        metadata: metadatas[i],
      );
    });
  }
}
