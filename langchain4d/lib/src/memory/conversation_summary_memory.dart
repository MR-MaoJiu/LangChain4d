import 'package:langchain4d_core/langchain4d_core.dart';

/// 对话摘要记忆
class ConversationSummaryMemory implements Memory {
  /// 聊天模型（用于生成摘要）
  final ChatModel? llm;

  /// 摘要
  String _summary = '';

  /// 返回键
  final String memoryKey;

  /// 输入键
  final String inputKey;

  /// 输出键
  final String outputKey;

  /// 最大摘要长度
  final int maxTokenLimit;

  /// 创建对话摘要记忆
  ConversationSummaryMemory({
    this.llm,
    this.memoryKey = 'history',
    this.inputKey = 'input',
    this.outputKey = 'output',
    this.maxTokenLimit = 2000,
  });

  @override
  Future<void> saveContext({
    required Map<String, dynamic> inputs,
    required Map<String, dynamic> outputs,
  }) async {
    final input = inputs[inputKey] as String?;
    final output = outputs[outputKey] as String?;

    if (input != null && output != null) {
      if (llm != null) {
        // 使用 LLM 生成摘要
        final prompt = _summary.isEmpty
            ? 'Summarize the following conversation:\n'
                'Human: $input\n'
                'AI: $output\n'
                'Summary:'
            : 'Previous summary: $_summary\n\n'
                'New conversation:\n'
                'Human: $input\n'
                'AI: $output\n\n'
                'Create an updated summary that incorporates the new information while keeping it concise:';
        
        try {
          final response = await llm!.generate([
            SystemMessage(
              content: 'You are a helpful assistant that creates concise summaries of conversations. '
                  'Keep summaries brief but informative, focusing on key points and context.',
            ),
            HumanMessage(content: prompt),
          ]);
          _summary = response.content.trim();
        } catch (e) {
          // 如果 LLM 调用失败，回退到简单追加
          _summary += '\nHuman: $input\nAI: $output';
        }
      } else {
        // 没有 LLM，简单追加
        if (_summary.isEmpty) {
          _summary = 'Human: $input\nAI: $output';
        } else {
          _summary += '\nHuman: $input\nAI: $output';
        }
        
        // 如果摘要太长，截断
        if (_summary.length > maxTokenLimit * 4) {
          // 简单截断，保留最后的部分
          final lines = _summary.split('\n');
          if (lines.length > 10) {
            _summary = lines.sublist(lines.length - 10).join('\n');
          }
        }
      }
    }
  }

  @override
  Future<MemoryVariables> loadMemoryVariables([
    Map<String, dynamic>? inputs,
  ]) async {
    return MemoryVariables({
      memoryKey: _summary,
    });
  }

  @override
  Future<void> clear() async {
    _summary = '';
  }
}
