/// OpenAI 模型名称常量
class OpenAIModels {
  // GPT-4 系列
  static const String gpt4 = 'gpt-4';
  static const String gpt4Turbo = 'gpt-4-turbo-preview';
  static const String gpt4o = 'gpt-4o';
  static const String gpt4oMini = 'gpt-4o-mini';

  // GPT-3.5 系列
  static const String gpt35Turbo = 'gpt-3.5-turbo';
  static const String gpt35Turbo16k = 'gpt-3.5-turbo-16k';

  // 嵌入模型
  static const String textEmbedding3Small = 'text-embedding-3-small';
  static const String textEmbedding3Large = 'text-embedding-3-large';
  static const String textEmbeddingAda002 = 'text-embedding-ada-002';
}

/// OpenAI 聊天消息角色
enum OpenAIChatRole {
  system,
  user,
  assistant,
  tool,
}

extension OpenAIChatRoleExtension on OpenAIChatRole {
  String get value {
    switch (this) {
      case OpenAIChatRole.system:
        return 'system';
      case OpenAIChatRole.user:
        return 'user';
      case OpenAIChatRole.assistant:
        return 'assistant';
      case OpenAIChatRole.tool:
        return 'tool';
    }
  }
}
