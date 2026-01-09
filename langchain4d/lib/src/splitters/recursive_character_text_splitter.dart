import 'package:langchain4d_core/langchain4d_core.dart';
import 'text_splitter.dart';

/// 递归字符文本分割器
class RecursiveCharacterTextSplitter extends TextSplitter {
  /// 分隔符列表（按优先级）
  final List<String> separators;

  /// 创建递归字符文本分割器
  const RecursiveCharacterTextSplitter({
    super.chunkSize = 1000,
    super.chunkOverlap = 200,
    this.separators = const ['\n\n', '\n', ' ', ''],
  });

  @override
  List<String> splitText(String text) {
    final splits = <String>[];
    _splitTextRecursive(text, splits);
    return splits;
  }

  void _splitTextRecursive(String text, List<String> splits) {
    if (text.length <= chunkSize) {
      splits.add(text);
      return;
    }

    String? separator;
    String? separatorIndex;

    // 找到第一个匹配的分隔符
    for (final sep in separators) {
      final index = text.indexOf(sep);
      if (index != -1) {
        separator = sep;
        separatorIndex = text.substring(0, index + sep.length);
        break;
      }
    }

    if (separator == null || separatorIndex == null) {
      // 没有找到分隔符，直接分割
      splits.add(text.substring(0, chunkSize));
      final remaining = text.substring(chunkSize - chunkOverlap);
      if (remaining.isNotEmpty) {
        _splitTextRecursive(remaining, splits);
      }
      return;
    }

    final chunk = separatorIndex;
    if (chunk.length <= chunkSize) {
      splits.add(chunk);
      final remaining = text.substring(chunk.length);
      if (remaining.isNotEmpty) {
        _splitTextRecursive(remaining, splits);
      }
    } else {
      // 块太大，继续递归分割
      _splitTextRecursive(chunk, splits);
      final remaining = text.substring(chunk.length);
      if (remaining.isNotEmpty) {
        _splitTextRecursive(remaining, splits);
      }
    }
  }
}
