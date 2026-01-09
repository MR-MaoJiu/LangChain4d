import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:langchain4d_core/langchain4d_core.dart';
import 'ollama_client.dart';

/// Ollama 聊天模型实现
class OllamaChatModel implements ChatModel {
  /// 客户端
  final OllamaClient client;

  /// 模型名称
  @override
  final String modelName;

  /// 温度（0-2）
  final double? temperature;

  /// Top-p 采样
  final double? topP;

  /// Top-k 采样
  final int? topK;

  /// 创建 Ollama 聊天模型
  OllamaChatModel({
    required String baseUrl,
    required this.modelName,
    http.Client? httpClient,
    this.temperature,
    this.topP,
    this.topK,
  }) : client = OllamaClient(
          baseUrl: baseUrl,
          client: httpClient,
        );

  /// 将消息转换为 Ollama 格式
  List<Map<String, dynamic>> _messagesToOllama(List<BaseMessage> messages) {
    return messages.map((msg) {
      if (msg is SystemMessage) {
        return {
          'role': 'system',
          'content': msg.content,
        };
      } else if (msg is HumanMessage) {
        return {
          'role': 'user',
          'content': msg.content,
        };
      } else if (msg is AIMessage) {
        return {
          'role': 'assistant',
          'content': msg.content,
        };
      } else if (msg is ToolMessage) {
        return {
          'role': 'user',
          'content': 'Tool result: ${msg.content}',
        };
      }
      throw ArgumentError('Unsupported message type: ${msg.runtimeType}');
    }).toList();
  }

  @override
  Future<ChatResponse> generate(
    List<BaseMessage> messages, {
    Map<String, dynamic>? options,
  }) async {
    final body = <String, dynamic>{
      'model': modelName,
      'messages': _messagesToOllama(messages),
      'stream': false, // 明确指定非流式
    };

    if (temperature != null || topP != null || topK != null) {
      body['options'] = <String, dynamic>{};
      if (temperature != null) body['options']['temperature'] = temperature;
      if (topP != null) body['options']['top_p'] = topP;
      if (topK != null) body['options']['top_k'] = topK;
    }

    if (options != null) {
      body.addAll(options);
    }

    final response = await client.chatCompletion(body);
    final message = response['message'] as Map<String, dynamic>?;

    return ChatResponse(
      message: AIMessage(
        content: message?['content'] as String? ?? '',
      ),
      modelName: response['model'] as String? ?? modelName,
      metadata: {
        'done': response['done'] as bool? ?? true,
        if (response['total_duration'] != null) 'total_duration': response['total_duration'],
        if (response['load_duration'] != null) 'load_duration': response['load_duration'],
        if (response['prompt_eval_count'] != null) 'prompt_eval_count': response['prompt_eval_count'],
        if (response['eval_count'] != null) 'eval_count': response['eval_count'],
      },
    );
  }

  @override
  Stream<ChatResponse> stream(
    List<BaseMessage> messages, {
    Map<String, dynamic>? options,
  }) async* {
    final body = <String, dynamic>{
      'model': modelName,
      'messages': _messagesToOllama(messages),
      'stream': true,
    };

    if (temperature != null) {
      body['options'] = {
        'temperature': temperature,
        if (topP != null) 'top_p': topP,
        if (topK != null) 'top_k': topK,
      };
    }

    if (options != null) {
      body.addAll(options);
    }

    String currentContent = '';

    await for (final chunk in client.chatCompletionStream(body)) {
      try {
        final json = jsonDecode(chunk.trim()) as Map<String, dynamic>;
        final message = json['message'] as Map<String, dynamic>?;
        
        if (message != null) {
          final content = message['content'] as String?;
          if (content != null && content.isNotEmpty) {
            // 累积内容
            currentContent += content;
            // 只返回新增的内容部分（用于流式显示）
            yield ChatResponse(
              message: AIMessage(content: content),
              modelName: json['model'] as String? ?? modelName,
            );
          }
        }

        if (json['done'] == true) {
          // 最后返回完整内容（如果需要）
          yield ChatResponse(
            message: AIMessage(content: currentContent),
            modelName: json['model'] as String? ?? modelName,
            metadata: {
              'done': true,
              if (json['total_duration'] != null) 'total_duration': json['total_duration'],
              if (json['load_duration'] != null) 'load_duration': json['load_duration'],
              if (json['prompt_eval_count'] != null) 'prompt_eval_count': json['prompt_eval_count'],
              if (json['eval_count'] != null) 'eval_count': json['eval_count'],
            },
          );
          break;
        }
      } catch (e) {
        // 忽略解析错误，继续处理下一个 chunk
      }
    }
  }

  @override
  Future<ChatResponse> generateWithTools(
    List<BaseMessage> messages,
    List<FunctionTool> tools, {
    Map<String, dynamic>? options,
  }) async {
    // Ollama 目前不支持工具调用，使用普通生成
    return generate(messages, options: options);
  }

  @override
  Stream<ChatResponse> streamWithTools(
    List<BaseMessage> messages,
    List<FunctionTool> tools, {
    Map<String, dynamic>? options,
  }) {
    // Ollama 目前不支持工具调用，使用普通流式生成
    return stream(messages, options: options);
  }
}
