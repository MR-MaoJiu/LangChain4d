import '../message.dart';

/// 聊天模型响应
class ChatResponse {
  /// 生成的消息
  final AIMessage message;

  /// 使用的 token 数量（如果可用）
  final TokenUsage? tokenUsage;

  /// 模型名称
  final String? modelName;

  /// 响应元数据
  final Map<String, dynamic> metadata;

  const ChatResponse({
    required this.message,
    this.tokenUsage,
    this.modelName,
    this.metadata = const {},
  });

  /// 消息内容（便捷属性）
  String get content => message.content;
}

/// Token 使用统计
class TokenUsage {
  /// 提示 token 数
  final int promptTokens;

  /// 完成 token 数
  final int completionTokens;

  /// 总 token 数
  int get totalTokens => promptTokens + completionTokens;

  const TokenUsage({
    required this.promptTokens,
    required this.completionTokens,
  });

  /// 从 JSON 创建
  factory TokenUsage.fromJson(Map<String, dynamic> json) {
    return TokenUsage(
      promptTokens: json['prompt_tokens'] as int? ?? 0,
      completionTokens: json['completion_tokens'] as int? ?? 0,
    );
  }

  /// 转换为 JSON
  Map<String, dynamic> toJson() {
    return {
      'prompt_tokens': promptTokens,
      'completion_tokens': completionTokens,
      'total_tokens': totalTokens,
    };
  }
}

/// 聊天模型抽象接口
abstract class ChatModel {
  /// 模型名称
  String get modelName;

  /// 生成响应
  Future<ChatResponse> generate(
    List<BaseMessage> messages, {
    Map<String, dynamic>? options,
  });

  /// 流式生成响应
  Stream<ChatResponse> stream(
    List<BaseMessage> messages, {
    Map<String, dynamic>? options,
  });

  /// 使用工具生成响应
  Future<ChatResponse> generateWithTools(
    List<BaseMessage> messages,
    List<FunctionTool> tools, {
    Map<String, dynamic>? options,
  });

  /// 流式生成（带工具）
  Stream<ChatResponse> streamWithTools(
    List<BaseMessage> messages,
    List<FunctionTool> tools, {
    Map<String, dynamic>? options,
  });
}

/// 函数工具定义（用于函数调用）
class FunctionTool {
  /// 工具名称
  final String name;

  /// 工具描述
  final String description;

  /// 参数模式（JSON Schema）
  final Map<String, dynamic> parameters;

  const FunctionTool({
    required this.name,
    required this.description,
    required this.parameters,
  });

  /// 从 JSON 创建
  factory FunctionTool.fromJson(Map<String, dynamic> json) {
    return FunctionTool(
      name: json['name'] as String,
      description: json['description'] as String,
      parameters: json['parameters'] as Map<String, dynamic>,
    );
  }

  /// 转换为 JSON
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'parameters': parameters,
    };
  }
}
