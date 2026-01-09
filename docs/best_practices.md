# LangChain4d 最佳实践

本文档提供了使用 LangChain4d 的最佳实践和建议。

## 1. 模型选择

### 选择合适的模型

- **开发测试**: 使用 Ollama 本地模型，成本低，响应快
- **生产环境**: 根据需求选择 OpenAI、Anthropic 等商业模型
- **嵌入任务**: 选择专门的嵌入模型，不要使用聊天模型

```dart
// 开发环境
final chatModel = OllamaChatModel(
  baseUrl: 'http://127.0.0.1:11434',
  modelName: 'qwen3-vl:8b',
);

// 生产环境
final chatModel = OpenAIChatModel(
  apiKey: apiKey,
  model: OpenAIModels.gpt4,
);
```

### 模型参数调优

```dart
// 创造性任务：提高 temperature
final creativeModel = OllamaChatModel(
  baseUrl: baseUrl,
  modelName: modelName,
  temperature: 0.9,  // 更高的创造性
);

// 精确任务：降低 temperature
final preciseModel = OllamaChatModel(
  baseUrl: baseUrl,
  modelName: modelName,
  temperature: 0.1,  // 更精确的输出
);
```

## 2. 提示工程

### 编写清晰的提示

```dart
// 好的提示：明确、具体
final goodPrompt = PromptTemplateImpl(
  template: '''
你是一个专业的编程助手。请回答以下问题：
问题：{question}
要求：
1. 提供代码示例
2. 解释关键概念
3. 给出最佳实践建议
''',
  inputVariables: ['question'],
);

// 不好的提示：模糊、不具体
final badPrompt = PromptTemplateImpl(
  template: '回答：{question}',
  inputVariables: ['question'],
);
```

### 使用系统消息

```dart
final messages = [
  SystemMessage(
    content: '你是一个专业的 Dart 编程助手，擅长 Flutter 开发。',
  ),
  HumanMessage(content: '如何创建一个 StatefulWidget？'),
];
```

### 少样本学习

```dart
final prompt = PromptTemplateImpl(
  template: '''
示例1：
输入：翻译成英语：你好
输出：Hello

示例2：
输入：翻译成英语：世界
输出：World

现在请翻译：
输入：{text}
输出：
''',
  inputVariables: ['text'],
);
```

## 3. 向量存储优化

### 选择合适的向量存储

- **小规模数据（<1000 文档）**: 使用 `InMemoryVectorStore`
- **中等规模数据（1000-10000 文档）**: 使用 `FileVectorStore`
- **大规模数据（>10000 文档）**: 使用专业向量数据库（Pinecone、Chroma 等）

### 文档分割策略

```dart
final splitter = RecursiveCharacterTextSplitter(
  chunkSize: 500,      // 块大小
  chunkOverlap: 50,    // 重叠大小
  separators: ['\n\n', '\n', ' ', ''],  // 分割符优先级
);

final chunks = await splitter.splitDocuments(documents);
```

### 相似度搜索优化

```dart
// 使用带分数的搜索，过滤低质量结果
final results = await vectorStore.similaritySearchWithScore(
  query: query,
  k: 10,  // 获取更多结果
);

// 过滤低相似度结果
final filteredResults = results
    .where((r) => r.score > 0.7)  // 只保留相似度 > 0.7 的结果
    .take(5)  // 取前 5 个
    .toList();
```

## 4. RAG 系统优化

### 改进检索质量

```dart
// 1. 使用更好的嵌入模型
final embeddingModel = OpenAIEmbeddingModel(
  apiKey: apiKey,
  model: 'text-embedding-3-large',  // 使用更大的模型
);

// 2. 优化提示模板
final ragChain = RetrievalQAChain(
  llm: chatModel,
  retriever: retriever,
  prompt: PromptTemplateImpl(
    template: '''
基于以下上下文回答问题。如果上下文中没有相关信息，请说"我不知道"。

上下文：
{context}

问题：{question}

答案：
''',
    inputVariables: ['context', 'question'],
  ),
);
```

### 处理空结果

```dart
final results = await retriever.getRelevantDocuments(query);

if (results.isEmpty) {
  // 处理空结果：返回默认响应或使用其他策略
  return '抱歉，我没有找到相关信息。';
}
```

## 5. 记忆管理

### 选择合适的记忆类型

```dart
// 短对话：使用缓冲区记忆
final shortMemory = ConversationBufferMemory();

// 长对话：使用摘要记忆
final longMemory = ConversationSummaryMemory(
  llm: chatModel,
  maxTokenLimit: 2000,
);
```

### 控制记忆大小

```dart
final memory = ConversationSummaryMemory(
  llm: chatModel,
  maxTokenLimit: 1000,  // 限制 token 数量
);

// 定期清理旧记忆
if (memory.getTokenCount() > maxTokens) {
  await memory.clear();
}
```

## 6. 错误处理

### 完善的错误处理

```dart
Future<String> safeGenerate(List<BaseMessage> messages) async {
  try {
    final response = await chatModel.generate(messages);
    return response.content;
  } on APIException catch (e) {
    if (e.statusCode == 429) {
      // 速率限制：等待后重试
      await Future.delayed(Duration(seconds: 5));
      return safeGenerate(messages);
    }
    rethrow;
  } on LangChainException catch (e) {
    // 记录错误
    logger.error('LangChain error: ${e.message}');
    return '抱歉，发生了错误。';
  } catch (e) {
    // 未知错误
    logger.error('Unknown error: $e');
    return '抱歉，发生了未知错误。';
  }
}
```

### 使用重试策略

```dart
final retryPolicy = RetryPolicy(
  maxRetries: 3,
  backoffFactor: 2.0,
  retryableExceptions: [APIException],
);

try {
  final response = await retryPolicy.execute(() async {
    return await chatModel.generate(messages);
  });
} catch (e) {
  // 处理重试失败
}
```

## 7. 性能优化

### 批量处理

```dart
// 批量嵌入文档
final embeddings = await embeddingModel.embedDocuments(documents);

// 批量执行链
final results = await chain.batch(inputs);
```

### 流式处理

```dart
// 使用流式响应减少延迟
await for (final chunk in chatModel.stream(messages)) {
  // 实时处理，提升用户体验
  stdout.write(chunk.content);
}
```

### 缓存机制

```dart
// 缓存常用查询结果
final cache = <String, String>{};

Future<String> cachedQuery(String query) async {
  if (cache.containsKey(query)) {
    return cache[query]!;
  }
  
  final result = await ragChain.invoke({'query': query});
  cache[query] = result['result'] as String;
  return cache[query]!;
}
```

## 8. 安全性

### API 密钥管理

```dart
// 从环境变量读取
final apiKey = Platform.environment['OPENAI_API_KEY'];

if (apiKey == null) {
  throw ConfigurationException('OPENAI_API_KEY 未设置');
}

final chatModel = OpenAIChatModel(apiKey: apiKey);
```

### 输入验证

```dart
String validateInput(String input) {
  if (input.isEmpty) {
    throw ValidationException('输入不能为空');
  }
  
  if (input.length > 10000) {
    throw ValidationException('输入过长');
  }
  
  // 检查恶意内容
  if (_containsMaliciousContent(input)) {
    throw ValidationException('输入包含不安全内容');
  }
  
  return input;
}
```

### 工具安全

```dart
// 谨慎使用代码执行工具
final executor = CodeExecutionTool();

// 验证输入
if (!_isSafeCode(input)) {
  throw ValidationException('不安全的代码');
}

final output = await executor.call(input);
```

## 9. 测试

### 单元测试

```dart
void main() {
  test('LLMChain should format prompt correctly', () {
    final chain = LLMChain(
      llm: mockChatModel,
      prompt: PromptTemplateImpl(
        template: 'Hello {name}!',
        inputVariables: ['name'],
      ),
    );
    
    final result = await chain.invoke({'name': 'World'});
    expect(result['text'], contains('Hello World'));
  });
}
```

### Mock 服务

```dart
class MockChatModel implements ChatModel {
  @override
  Future<ChatResponse> generate(List<BaseMessage> messages) async {
    return ChatResponse(
      message: AIMessage(content: 'Mock response'),
    );
  }
  
  // 实现其他方法...
}
```

## 10. 日志和监控

### 使用回调处理器

```dart
final callback = StreamingStdOutCallbackHandler();
final manager = CallbackManager();
manager.addHandler(callback);

final chain = LLMChain(
  llm: chatModel,
  prompt: prompt,
  callbacks: manager,
);
```

### 结构化日志

```dart
import 'package:langchain4d_enterprise/langchain4d_enterprise.dart';

final logger = StructuredLogger();

logger.info('LLM request', {
  'model': modelName,
  'input_length': input.length,
  'timestamp': DateTime.now().toIso8601String(),
});
```

### 指标收集

```dart
import 'package:langchain4d_enterprise/langchain4d_enterprise.dart';

final metrics = MetricsCollector();

metrics.incrementCounter('llm.requests');
metrics.recordDuration('llm.response_time', duration);
```

## 11. 代码组织

### 模块化设计

```dart
// models.dart
class ChatService {
  final ChatModel chatModel;
  
  ChatService(this.chatModel);
  
  Future<String> chat(String message) async {
    final response = await chatModel.generate([
      HumanMessage(content: message),
    ]);
    return response.content;
  }
}

// rag_service.dart
class RAGService {
  final RAGPipeline pipeline;
  
  RAGService(this.pipeline);
  
  Future<String> query(String question) async {
    return await pipeline.query(question);
  }
}
```

### 配置管理

```dart
class AppConfig {
  final String openaiApiKey;
  final String ollamaBaseUrl;
  final String modelName;
  
  AppConfig.fromEnvironment()
      : openaiApiKey = Platform.environment['OPENAI_API_KEY'] ?? '',
        ollamaBaseUrl = Platform.environment['OLLAMA_BASE_URL'] ?? 'http://127.0.0.1:11434',
        modelName = Platform.environment['MODEL_NAME'] ?? 'qwen3-vl:8b';
}
```

## 12. Flutter 集成

### 平台检测

```dart
import 'dart:io';

final isMobile = Platform.isAndroid || Platform.isIOS;

final vectorStore = isMobile
    ? InMemoryVectorStore(embeddingModel: embeddingModel)
    : FileVectorStore(
        embeddingModel: embeddingModel,
        filePath: '/path/to/vectors.json',
      );
```

### 异步 UI 更新

```dart
class ChatWidget extends StatefulWidget {
  @override
  _ChatWidgetState createState() => _ChatWidgetState();
}

class _ChatWidgetState extends State<ChatWidget> {
  String _response = '';
  
  Future<void> _chat(String message) async {
    final response = await chatModel.generate([
      HumanMessage(content: message),
    ]);
    
    setState(() {
      _response = response.content;
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Text(_response);
  }
}
```

## 总结

遵循这些最佳实践可以帮助你：

1. 提高代码质量和可维护性
2. 优化性能和用户体验
3. 增强安全性和可靠性
4. 简化测试和调试
5. 更好地组织代码结构

记住：最佳实践是指导原则，根据你的具体需求进行调整。
