import 'dart:io';
import 'package:langchain4d_core/langchain4d_core.dart';

/// 流式标准输出回调处理器
class StreamingStdOutCallbackHandler implements CallbackHandler {
  @override
  Future<void> handleEvent(CallbackEvent event) async {
    switch (event.type) {
      case CallbackEventType.llmStart:
        stdout.write('🤖 LLM Start: ');
        break;
      case CallbackEventType.llmEnd:
        stdout.writeln('✅ LLM End');
        break;
      case CallbackEventType.chainStart:
        stdout.write('🔗 Chain Start: ');
        break;
      case CallbackEventType.chainEnd:
        stdout.writeln('✅ Chain End');
        break;
      case CallbackEventType.chainError:
      case CallbackEventType.llmError:
      case CallbackEventType.toolError:
        stderr.writeln('❌ Error: ${event.data}');
        break;
      case CallbackEventType.toolStart:
        stdout.write('🔧 Tool Start: ');
        break;
      case CallbackEventType.toolEnd:
        stdout.writeln('✅ Tool End');
        break;
      case CallbackEventType.agentAction:
        stdout.write('🤖 Agent Action: ');
        break;
      case CallbackEventType.agentFinish:
        stdout.writeln('✅ Agent Finish');
        break;
    }
  }

  @override
  Future<void> onChainStart(Map<String, dynamic> data) async {
    await handleEvent(CallbackEvent(
      type: CallbackEventType.chainStart,
      data: data,
    ));
  }

  @override
  Future<void> onChainEnd(Map<String, dynamic> data) async {
    await handleEvent(CallbackEvent(
      type: CallbackEventType.chainEnd,
      data: data,
    ));
  }

  @override
  Future<void> onChainError(Object error, StackTrace stackTrace) async {
    await handleEvent(CallbackEvent(
      type: CallbackEventType.chainError,
      data: {
        'error': error.toString(),
        'stackTrace': stackTrace.toString(),
      },
    ));
  }

  @override
  Future<void> onLLMStart(Map<String, dynamic> data) async {
    await handleEvent(CallbackEvent(
      type: CallbackEventType.llmStart,
      data: data,
    ));
  }

  @override
  Future<void> onLLMEnd(Map<String, dynamic> data) async {
    await handleEvent(CallbackEvent(
      type: CallbackEventType.llmEnd,
      data: data,
    ));
  }

  @override
  Future<void> onLLMError(Object error, StackTrace stackTrace) async {
    await handleEvent(CallbackEvent(
      type: CallbackEventType.llmError,
      data: {
        'error': error.toString(),
        'stackTrace': stackTrace.toString(),
      },
    ));
  }

  @override
  Future<void> onToolStart(Map<String, dynamic> data) async {
    await handleEvent(CallbackEvent(
      type: CallbackEventType.toolStart,
      data: data,
    ));
  }

  @override
  Future<void> onToolEnd(Map<String, dynamic> data) async {
    await handleEvent(CallbackEvent(
      type: CallbackEventType.toolEnd,
      data: data,
    ));
  }

  @override
  Future<void> onToolError(Object error, StackTrace stackTrace) async {
    await handleEvent(CallbackEvent(
      type: CallbackEventType.toolError,
      data: {
        'error': error.toString(),
        'stackTrace': stackTrace.toString(),
      },
    ));
  }

  @override
  Future<void> onAgentAction(Map<String, dynamic> data) async {
    await handleEvent(CallbackEvent(
      type: CallbackEventType.agentAction,
      data: data,
    ));
  }

  @override
  Future<void> onAgentFinish(Map<String, dynamic> data) async {
    await handleEvent(CallbackEvent(
      type: CallbackEventType.agentFinish,
      data: data,
    ));
  }
}
