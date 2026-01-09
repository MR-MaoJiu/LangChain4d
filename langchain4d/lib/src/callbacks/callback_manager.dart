import 'package:langchain4d_core/langchain4d_core.dart';

/// 回调管理器
class CallbackManager {
  /// 回调处理器列表
  final List<CallbackHandler> handlers;

  /// 创建回调管理器
  CallbackManager({List<CallbackHandler>? handlers})
      : handlers = handlers ?? [];

  /// 添加处理器
  void addHandler(CallbackHandler handler) {
    handlers.add(handler);
  }

  /// 移除处理器
  void removeHandler(CallbackHandler handler) {
    handlers.remove(handler);
  }

  /// 触发链开始
  Future<void> onChainStart(Map<String, dynamic> data) async {
    for (final handler in handlers) {
      await handler.onChainStart(data);
    }
  }

  /// 触发链结束
  Future<void> onChainEnd(Map<String, dynamic> data) async {
    for (final handler in handlers) {
      await handler.onChainEnd(data);
    }
  }

  /// 触发链错误
  Future<void> onChainError(
    Object error,
    StackTrace stackTrace,
  ) async {
    for (final handler in handlers) {
      await handler.onChainError(error, stackTrace);
    }
  }

  /// 触发 LLM 开始
  Future<void> onLLMStart(Map<String, dynamic> data) async {
    for (final handler in handlers) {
      await handler.onLLMStart(data);
    }
  }

  /// 触发 LLM 结束
  Future<void> onLLMEnd(Map<String, dynamic> data) async {
    for (final handler in handlers) {
      await handler.onLLMEnd(data);
    }
  }

  /// 触发 LLM 错误
  Future<void> onLLMError(
    Object error,
    StackTrace stackTrace,
  ) async {
    for (final handler in handlers) {
      await handler.onLLMError(error, stackTrace);
    }
  }
}
