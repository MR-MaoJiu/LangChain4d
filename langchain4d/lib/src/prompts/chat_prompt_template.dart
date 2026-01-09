import 'package:langchain4d_core/langchain4d_core.dart';

/// 聊天提示模板
class ChatPromptTemplate {
  /// 消息模板列表
  final List<MessageTemplate> messages;

  /// 创建聊天提示模板
  ChatPromptTemplate({required this.messages});

  /// 格式化消息
  List<BaseMessage> formatMessages(Map<String, dynamic> values) {
    return messages.map((msg) => msg.format(values)).toList();
  }
}

/// 消息模板
class MessageTemplate {
  /// 消息角色
  final String role;

  /// 内容模板
  final String content;

  /// 创建消息模板
  MessageTemplate({
    required this.role,
    required this.content,
  });

  /// 格式化消息
  BaseMessage format(Map<String, dynamic> values) {
    String formattedContent = content;
    for (final entry in values.entries) {
      formattedContent = formattedContent.replaceAll(
        '{{${entry.key}}}',
        entry.value.toString(),
      );
    }

    switch (role.toLowerCase()) {
      case 'system':
        return SystemMessage(content: formattedContent);
      case 'user':
      case 'human':
        return HumanMessage(content: formattedContent);
      case 'assistant':
      case 'ai':
        return AIMessage(content: formattedContent);
      default:
        return HumanMessage(content: formattedContent);
    }
  }
}
