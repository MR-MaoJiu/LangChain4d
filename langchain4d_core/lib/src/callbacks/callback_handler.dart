/// 回调事件类型
enum CallbackEventType {
  /// 链开始
  chainStart,

  /// 链结束
  chainEnd,

  /// 链错误
  chainError,

  /// LLM 开始
  llmStart,

  /// LLM 结束
  llmEnd,

  /// LLM 错误
  llmError,

  /// 工具开始
  toolStart,

  /// 工具结束
  toolEnd,

  /// 工具错误
  toolError,

  /// 代理动作
  agentAction,

  /// 代理结束
  agentFinish,
}

/// 回调事件
class CallbackEvent {
  /// 事件类型
  final CallbackEventType type;

  /// 事件数据
  final Map<String, dynamic> data;

  /// 时间戳
  final DateTime timestamp;

  CallbackEvent({
    required this.type,
    required this.data,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  @override
  String toString() => 'CallbackEvent(type: $type, timestamp: $timestamp)';
}

/// 回调处理器抽象接口
abstract class CallbackHandler {
  /// 处理回调事件
  Future<void> handleEvent(CallbackEvent event);

  /// 链开始
  Future<void> onChainStart(Map<String, dynamic> data) async {
    await handleEvent(CallbackEvent(
      type: CallbackEventType.chainStart,
      data: data,
    ));
  }

  /// 链结束
  Future<void> onChainEnd(Map<String, dynamic> data) async {
    await handleEvent(CallbackEvent(
      type: CallbackEventType.chainEnd,
      data: data,
    ));
  }

  /// 链错误
  Future<void> onChainError(Object error, StackTrace stackTrace) async {
    await handleEvent(CallbackEvent(
      type: CallbackEventType.chainError,
      data: {
        'error': error.toString(),
        'stackTrace': stackTrace.toString(),
      },
    ));
  }

  /// LLM 开始
  Future<void> onLLMStart(Map<String, dynamic> data) async {
    await handleEvent(CallbackEvent(
      type: CallbackEventType.llmStart,
      data: data,
    ));
  }

  /// LLM 结束
  Future<void> onLLMEnd(Map<String, dynamic> data) async {
    await handleEvent(CallbackEvent(
      type: CallbackEventType.llmEnd,
      data: data,
    ));
  }

  /// LLM 错误
  Future<void> onLLMError(Object error, StackTrace stackTrace) async {
    await handleEvent(CallbackEvent(
      type: CallbackEventType.llmError,
      data: {
        'error': error.toString(),
        'stackTrace': stackTrace.toString(),
      },
    ));
  }

  /// 工具开始
  Future<void> onToolStart(Map<String, dynamic> data) async {
    await handleEvent(CallbackEvent(
      type: CallbackEventType.toolStart,
      data: data,
    ));
  }

  /// 工具结束
  Future<void> onToolEnd(Map<String, dynamic> data) async {
    await handleEvent(CallbackEvent(
      type: CallbackEventType.toolEnd,
      data: data,
    ));
  }

  /// 工具错误
  Future<void> onToolError(Object error, StackTrace stackTrace) async {
    await handleEvent(CallbackEvent(
      type: CallbackEventType.toolError,
      data: {
        'error': error.toString(),
        'stackTrace': stackTrace.toString(),
      },
    ));
  }

  /// 代理动作
  Future<void> onAgentAction(Map<String, dynamic> data) async {
    await handleEvent(CallbackEvent(
      type: CallbackEventType.agentAction,
      data: data,
    ));
  }

  /// 代理结束
  Future<void> onAgentFinish(Map<String, dynamic> data) async {
    await handleEvent(CallbackEvent(
      type: CallbackEventType.agentFinish,
      data: data,
    ));
  }
}
