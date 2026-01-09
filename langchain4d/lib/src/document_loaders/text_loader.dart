import 'dart:io';
import 'dart:convert';
import 'package:langchain4d_core/langchain4d_core.dart';
import 'document_loader.dart';

/// 文本文件加载器
class TextLoader implements DocumentLoader {
  /// 文件路径
  final String filePath;

  /// 编码
  final Encoding encoding;

  /// 创建文本加载器
  TextLoader({
    required this.filePath,
    this.encoding = utf8,
  });

  @override
  Future<List<Document>> load() async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw ArgumentError('File not found: $filePath');
    }
    final content = await file.readAsString(encoding: encoding);
    return [
      Document(
        content: content,
        metadata: {
          'source': filePath,
          'type': 'text',
        },
      ),
    ];
  }

  @override
  Stream<Document> loadStream() async* {
    final docs = await load();
    for (final doc in docs) {
      yield doc;
    }
  }
}
