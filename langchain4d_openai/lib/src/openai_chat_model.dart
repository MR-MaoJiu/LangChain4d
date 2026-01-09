import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:langchain4d_core/langchain4d_core.dart';
import 'openai_client.dart';
import 'models/openai_models.dart';

/// OpenAI 聊天模型实现
class OpenAIChatModel implements ChatModel {
  /// 客户端
  final OpenAIClient client;

  /// 模型名称
  @override
  final String modelName;

  /// 温度（0-2）
  final double? temperature;

  /// 最大 token 数
  final int? maxTokens;

  /// Top-p 采样
  final double? topP;

  /// 频率惩罚
  final double? frequencyPenalty;

  /// 存在惩罚
  final double? presencePenalty;

  /// 创建 OpenAI 聊天模型
  OpenAIChatModel({
    required String apiKey,
    this.modelName = OpenAIModels.gpt35Turbo,
    String? baseUrl,
    http.Client? httpClient,
    this.temperature,
    this.maxTokens,
    this.topP,
    this.frequencyPenalty,
    this.presencePenalty,
  }) : client = OpenAIClient(
          apiKey: apiKey,
          baseUrl: baseUrl ?? 'https://api.openai.com/v1',
          client: httpClient,
        );

  /// 将消息转换为 OpenAI 格式
  List<Map<String, dynamic>> _messagesToOpenAI(List<BaseMessage> messages) {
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
        final result = <String, dynamic>{
          'role': 'assistant',
          'content': msg.content,
        };
        if (msg.toolCalls != null && msg.toolCalls!.isNotEmpty) {
          result['tool_calls'] = msg.toolCalls!.map((tc) {
            return {
              'id': tc.id,
              'type': 'function',
              'function': {
                'name': tc.name,
                'arguments': jsonEncode(tc.arguments),
              },
            };
          }).toList();
        }
        return result;
      } else if (msg is ToolMessage) {
        return {
          'role': 'tool',
          'content': msg.content,
          'tool_call_id': msg.toolCallId,
        };
      }
      throw ArgumentError('Unsupported message type: ${msg.runtimeType}');
    }).toList();
  }

  /// 将函数工具转换为 OpenAI 格式
  List<Map<String, dynamic>> _toolsToOpenAI(List<FunctionTool> tools) {
    return tools.map((tool) {
      return <String, dynamic>{
        'type': 'function',
        'function': {
          'name': tool.name,
          'description': tool.description,
          'parameters': tool.parameters,
        },
      };
    }).toList();
  }

  @override
  Future<ChatResponse> generate(
    List<BaseMessage> messages, {
    Map<String, dynamic>? options,
  }) async {
    final body = <String, dynamic>{
      'model': modelName,
      'messages': _messagesToOpenAI(messages),
    };

    if (temperature != null) body['temperature'] = temperature;
    if (maxTokens != null) body['max_tokens'] = maxTokens;
    if (topP != null) body['top_p'] = topP;
    if (frequencyPenalty != null) body['frequency_penalty'] = frequencyPenalty;
    if (presencePenalty != null) body['presence_penalty'] = presencePenalty;

    if (options != null) {
      body.addAll(options);
    }

    final response = await client.chatCompletion(body);
    final choice = (response['choices'] as List).first as Map<String, dynamic>;
    final message = choice['message'] as Map<String, dynamic>;
    final usage = response['usage'] as Map<String, dynamic>?;

    List<ToolCall>? toolCalls;
    if (message['tool_calls'] != null) {
      toolCalls = (message['tool_calls'] as List).map((tc) {
        final tcMap = tc as Map<String, dynamic>;
        return ToolCall(
          id: tcMap['id'] as String,
          name: tcMap['function']?['name'] as String? ?? '',
          arguments: jsonDecode(tcMap['function']?['arguments'] as String? ?? '{}')
              as Map<String, dynamic>,
        );
      }).toList();
    }

    return ChatResponse(
      message: AIMessage(
        content: message['content'] as String? ?? '',
        toolCalls: toolCalls,
      ),
      tokenUsage: usage != null
          ? TokenUsage.fromJson({
              'prompt_tokens': usage['prompt_tokens'],
              'completion_tokens': usage['completion_tokens'],
            })
          : null,
      modelName: response['model'] as String?,
    );
  }

  @override
  Stream<ChatResponse> stream(
    List<BaseMessage> messages, {
    Map<String, dynamic>? options,
  }) async* {
    final body = <String, dynamic>{
      'model': modelName,
      'messages': _messagesToOpenAI(messages),
      'stream': true,
    };

    if (temperature != null) body['temperature'] = temperature;
    if (maxTokens != null) body['max_tokens'] = maxTokens;
    if (topP != null) body['top_p'] = topP;
    if (frequencyPenalty != null) body['frequency_penalty'] = frequencyPenalty;
    if (presencePenalty != null) body['presence_penalty'] = presencePenalty;

    if (options != null) {
      body.addAll(options);
    }

    String? currentContent = '';
    String? currentModel;
    TokenUsage? tokenUsage;

    await for (final chunk in client.chatCompletionStream(body)) {
      try {
        final json = jsonDecode(chunk) as Map<String, dynamic>;
        final choices = json['choices'] as List?;
        if (choices != null && choices.isNotEmpty) {
          final choice = choices.first as Map<String, dynamic>;
          final delta = choice['delta'] as Map<String, dynamic>?;
          if (delta != null) {
            final content = delta['content'] as String?;
            if (content != null) {
              currentContent = (currentContent ?? '') + content;
            }
          }

          if (json['model'] != null) {
            currentModel = json['model'] as String;
          }

          if (json['usage'] != null) {
            final usage = json['usage'] as Map<String, dynamic>;
            tokenUsage = TokenUsage.fromJson({
              'prompt_tokens': usage['prompt_tokens'],
              'completion_tokens': usage['completion_tokens'],
            });
          }

          if (choice['finish_reason'] != null) {
            yield ChatResponse(
              message: AIMessage(content: currentContent ?? ''),
              tokenUsage: tokenUsage,
              modelName: currentModel,
            );
            currentContent = '';
          } else if (currentContent != null && currentContent.isNotEmpty) {
            yield ChatResponse(
              message: AIMessage(content: currentContent),
              modelName: currentModel,
            );
          }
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
    final body = <String, dynamic>{
      'model': modelName,
      'messages': _messagesToOpenAI(messages),
      'tools': _toolsToOpenAI(tools),
    };

    if (temperature != null) body['temperature'] = temperature;
    if (maxTokens != null) body['max_tokens'] = maxTokens;
    if (topP != null) body['top_p'] = topP;
    if (frequencyPenalty != null) body['frequency_penalty'] = frequencyPenalty;
    if (presencePenalty != null) body['presence_penalty'] = presencePenalty;

    if (options != null) {
      body.addAll(options);
    }

    final response = await client.chatCompletion(body);
    final choice = (response['choices'] as List).first as Map<String, dynamic>;
    final message = choice['message'] as Map<String, dynamic>;
    final usage = response['usage'] as Map<String, dynamic>?;

    List<ToolCall>? toolCalls;
    if (message['tool_calls'] != null) {
      toolCalls = (message['tool_calls'] as List).map((tc) {
        final tcMap = tc as Map<String, dynamic>;
        return ToolCall(
          id: tcMap['id'] as String,
          name: tcMap['function']?['name'] as String? ?? '',
          arguments: jsonDecode(tcMap['function']?['arguments'] as String? ?? '{}')
              as Map<String, dynamic>,
        );
      }).toList();
    }

    return ChatResponse(
      message: AIMessage(
        content: message['content'] as String? ?? '',
        toolCalls: toolCalls,
      ),
      tokenUsage: usage != null
          ? TokenUsage.fromJson({
              'prompt_tokens': usage['prompt_tokens'],
              'completion_tokens': usage['completion_tokens'],
            })
          : null,
      modelName: response['model'] as String?,
    );
  }

  @override
  Stream<ChatResponse> streamWithTools(
    List<BaseMessage> messages,
    List<FunctionTool> tools, {
    Map<String, dynamic>? options,
  }) async* {
    final body = <String, dynamic>{
      'model': modelName,
      'messages': _messagesToOpenAI(messages),
      'tools': _toolsToOpenAI(tools),
      'stream': true,
    };

    if (temperature != null) body['temperature'] = temperature;
    if (maxTokens != null) body['max_tokens'] = maxTokens;
    if (topP != null) body['top_p'] = topP;
    if (frequencyPenalty != null) body['frequency_penalty'] = frequencyPenalty;
    if (presencePenalty != null) body['presence_penalty'] = presencePenalty;

    if (options != null) {
      body.addAll(options);
    }

    String? currentContent = '';
    String? currentModel;
    TokenUsage? tokenUsage;
    List<ToolCall>? currentToolCalls;
    final Map<String, ToolCall> toolCallsMap = {};

    await for (final chunk in client.chatCompletionStream(body)) {
      try {
        final json = jsonDecode(chunk) as Map<String, dynamic>;
        final choices = json['choices'] as List?;
        if (choices != null && choices.isNotEmpty) {
          final choice = choices.first as Map<String, dynamic>;
          final delta = choice['delta'] as Map<String, dynamic>?;
          
          if (delta != null) {
            // 处理内容
            final content = delta['content'] as String?;
            if (content != null) {
              currentContent = (currentContent ?? '') + content;
            }

            // 处理工具调用
            final toolCalls = delta['tool_calls'] as List?;
            if (toolCalls != null) {
              for (final tc in toolCalls) {
                final tcMap = tc as Map<String, dynamic>;
                final index = tcMap['index'] as int?;
                final id = tcMap['id'] as String?;
                final function = tcMap['function'] as Map<String, dynamic>?;

                if (id != null) {
                  if (!toolCallsMap.containsKey(id)) {
                    toolCallsMap[id] = ToolCall(
                      id: id,
                      name: '',
                      arguments: <String, dynamic>{},
                    );
                  }

                  final toolCall = toolCallsMap[id]!;
                  if (function != null) {
                    final name = function['name'] as String?;
                    final arguments = function['arguments'] as String?;

                    if (name != null && name.isNotEmpty) {
                      toolCallsMap[id] = ToolCall(
                        id: id,
                        name: name,
                        arguments: toolCall.arguments,
                      );
                    }

                    if (arguments != null && arguments.isNotEmpty) {
                      try {
                        final existingArgs = toolCall.arguments;
                        final newArgs = jsonDecode(toolCall.arguments.isEmpty 
                            ? '{}' 
                            : jsonEncode(existingArgs)) as Map<String, dynamic>;
                        final partialArgs = jsonDecode(arguments) as Map<String, dynamic>?;
                        if (partialArgs != null) {
                          newArgs.addAll(partialArgs);
                        }
                        toolCallsMap[id] = ToolCall(
                          id: id,
                          name: toolCall.name,
                          arguments: newArgs,
                        );
                      } catch (_) {
                        // 忽略 JSON 解析错误，继续累积
                      }
                    }
                  }
                }
              }
            }
          }

          if (json['model'] != null) {
            currentModel = json['model'] as String;
          }

          if (json['usage'] != null) {
            final usage = json['usage'] as Map<String, dynamic>;
            tokenUsage = TokenUsage.fromJson({
              'prompt_tokens': usage['prompt_tokens'],
              'completion_tokens': usage['completion_tokens'],
            });
          }

          if (choice['finish_reason'] != null) {
            currentToolCalls = toolCallsMap.values.toList();
            yield ChatResponse(
              message: AIMessage(
                content: currentContent ?? '',
                toolCalls: currentToolCalls.isNotEmpty ? currentToolCalls : null,
              ),
              tokenUsage: tokenUsage,
              modelName: currentModel,
            );
            currentContent = '';
            toolCallsMap.clear();
          } else if (currentContent != null && currentContent.isNotEmpty) {
            yield ChatResponse(
              message: AIMessage(
                content: currentContent,
                toolCalls: toolCallsMap.values.isNotEmpty 
                    ? toolCallsMap.values.toList() 
                    : null,
              ),
              modelName: currentModel,
            );
          }
        }
      } catch (e) {
        // 忽略解析错误，继续处理下一个 chunk
      }
    }
  }
}
