/// 消息基类
abstract class BaseMessage {
  /// 消息内容
  final String content;

  /// 消息元数据
  final Map<String, dynamic> metadata;

  /// 创建消息
  const BaseMessage({
    required this.content,
    this.metadata = const {},
  });

  /// 消息类型
  String get type;

  /// 转换为 JSON
  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'content': content,
      'metadata': metadata,
    };
  }
}

/// 用户消息
class HumanMessage extends BaseMessage {
  const HumanMessage({
    required super.content,
    super.metadata,
  });

  @override
  String get type => 'human';

  @override
  String toString() => 'HumanMessage(content: $content)';
}

/// AI 消息
class AIMessage extends BaseMessage {
  /// 工具调用列表（如果有）
  final List<ToolCall>? toolCalls;

  const AIMessage({
    required super.content,
    super.metadata,
    this.toolCalls,
  });

  @override
  String get type => 'ai';

  @override
  Map<String, dynamic> toJson() {
    final json = super.toJson();
    if (toolCalls != null) {
      json['tool_calls'] = toolCalls!.map((tc) => tc.toJson()).toList();
    }
    return json;
  }

  @override
  String toString() => 'AIMessage(content: $content, toolCalls: $toolCalls)';
}

/// 系统消息
class SystemMessage extends BaseMessage {
  const SystemMessage({
    required super.content,
    super.metadata,
  });

  @override
  String get type => 'system';

  @override
  String toString() => 'SystemMessage(content: $content)';
}

/// 工具消息
class ToolMessage extends BaseMessage {
  /// 工具调用 ID
  final String toolCallId;

  const ToolMessage({
    required super.content,
    required this.toolCallId,
    super.metadata,
  });

  @override
  String get type => 'tool';

  @override
  Map<String, dynamic> toJson() {
    final json = super.toJson();
    json['tool_call_id'] = toolCallId;
    return json;
  }

  @override
  String toString() => 'ToolMessage(toolCallId: $toolCallId, content: $content)';
}

/// 工具调用
class ToolCall {
  /// 工具名称
  final String name;

  /// 工具参数
  final Map<String, dynamic> arguments;

  /// 调用 ID
  final String id;

  const ToolCall({
    required this.name,
    required this.arguments,
    required this.id,
  });

  /// 从 JSON 创建
  factory ToolCall.fromJson(Map<String, dynamic> json) {
    return ToolCall(
      name: json['name'] as String,
      arguments: json['arguments'] as Map<String, dynamic>,
      id: json['id'] as String,
    );
  }

  /// 转换为 JSON
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'arguments': arguments,
      'id': id,
    };
  }

  @override
  String toString() => 'ToolCall(name: $name, arguments: $arguments, id: $id)';
}

/// 消息类型别名
typedef Message = BaseMessage;
