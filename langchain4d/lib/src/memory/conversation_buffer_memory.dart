import 'package:langchain4d_core/langchain4d_core.dart';

/// 对话缓冲区记忆
class ConversationBufferMemory implements Memory {
  /// 存储的消息
  final List<BaseMessage> _chatHistory = [];

  /// 返回键
  final String memoryKey;

  /// 输入键
  final String inputKey;

  /// 输出键
  final String outputKey;

  /// 创建对话缓冲区记忆
  ConversationBufferMemory({
    this.memoryKey = 'history',
    this.inputKey = 'input',
    this.outputKey = 'output',
  });

  @override
  Future<void> saveContext({
    required Map<String, dynamic> inputs,
    required Map<String, dynamic> outputs,
  }) async {
    final input = inputs[inputKey] as String?;
    final output = outputs[outputKey] as String?;

    if (input != null) {
      _chatHistory.add(HumanMessage(content: input));
    }
    if (output != null) {
      _chatHistory.add(AIMessage(content: output));
    }
  }

  @override
  Future<MemoryVariables> loadMemoryVariables([
    Map<String, dynamic>? inputs,
  ]) async {
    final history = _chatHistory
        .map((msg) => '${msg.type}: ${msg.content}')
        .join('\n');
    return MemoryVariables({
      memoryKey: history,
      'messages': _chatHistory,
    });
  }

  @override
  Future<void> clear() async {
    _chatHistory.clear();
  }

  /// 获取聊天历史
  List<BaseMessage> get chatHistory => List.unmodifiable(_chatHistory);
}
