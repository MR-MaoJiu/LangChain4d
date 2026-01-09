# LangChain4d 快速开始指南

## 安装

### 1. 添加依赖

在 `pubspec.yaml` 中添加依赖：

```yaml
dependencies:
  langchain4d: ^0.1.0
  langchain4d_core: ^0.1.0
  
  # 选择你需要的集成模块
  langchain4d_openai: ^0.1.0    # OpenAI 支持
  langchain4d_ollama: ^0.1.0     # Ollama 支持
  langchain4d_local: ^0.1.0      # 本地向量存储
```

### 2. 安装依赖

```bash
dart pub get
```

## 快速开始

### 使用 Ollama（推荐用于本地开发）

#### 1. 安装 Ollama

访问 [Ollama 官网](https://ollama.ai/) 下载并安装。

#### 2. 启动 Ollama 服务

```bash
ollama serve
```

#### 3. 拉取模型

```bash
ollama pull qwen3-vl:8b
ollama pull nomic-embed-text:latest
```

#### 4. 编写第一个程序

```dart
import 'package:langchain4d/langchain4d.dart';
import 'package:langchain4d_ollama/langchain4d_ollama.dart';

void main() async {
  // 创建聊天模型
  final chatModel = OllamaChatModel(
    baseUrl: 'http://127.0.0.1:11434',
    modelName: 'qwen3-vl:8b',
  );

  // 发送消息
  final messages = [
    HumanMessage(content: '你好，请介绍一下你自己')
  ];

  // 生成响应
  final response = await chatModel.generate(messages);
  
  // 输出结果
  print('AI: ${response.content}');
}
```

#### 5. 运行程序

```bash
dart run main.dart
```

### 使用 OpenAI

#### 1. 获取 API 密钥

在 [OpenAI 官网](https://platform.openai.com/) 注册并获取 API 密钥。

#### 2. 设置环境变量（推荐）

```bash
export OPENAI_API_KEY='your-api-key-here'
```

#### 3. 编写程序

```dart
import 'dart:io';
import 'package:langchain4d/langchain4d.dart';
import 'package:langchain4d_openai/langchain4d_openai.dart';

void main() async {
  // 从环境变量读取 API 密钥
  final apiKey = Platform.environment['OPENAI_API_KEY'];
  
  if (apiKey == null) {
    print('请设置 OPENAI_API_KEY 环境变量');
    return;
  }

  // 创建聊天模型
  final chatModel = OpenAIChatModel(
    apiKey: apiKey,
    model: OpenAIModels.gpt35Turbo,
  );

  // 发送消息
  final messages = [
    HumanMessage(content: 'Hello, world!')
  ];

  // 生成响应
  final response = await chatModel.generate(messages);
  
  // 输出结果
  print('AI: ${response.content}');
}
```

## 核心概念

### 1. 消息类型

LangChain4d 使用消息对象来表示对话：

```dart
// 用户消息
final userMessage = HumanMessage(content: '你好');

// AI 消息
final aiMessage = AIMessage(content: '你好！有什么可以帮助你的吗？');

// 系统消息
final systemMessage = SystemMessage(
  content: '你是一个有用的助手。'
);

// 工具消息
final toolMessage = ToolMessage(
  content: '计算结果：42',
  toolCallId: 'call_123',
);
```

### 2. 流式响应

对于长文本生成，可以使用流式响应：

```dart
final messages = [HumanMessage(content: '请写一首诗')];

await for (final chunk in chatModel.stream(messages)) {
  stdout.write(chunk.content);
}
print(''); // 换行
```

### 3. 提示模板

使用提示模板来格式化输入：

```dart
import 'package:langchain4d/langchain4d.dart';

final prompt = PromptTemplateImpl(
  template: '请将以下文本翻译成{target_language}：{text}',
  inputVariables: ['target_language', 'text'],
);

final formatted = prompt.format({
  'target_language': '英语',
  'text': '你好，世界',
});
// 输出：请将以下文本翻译成英语：你好，世界
```

### 4. 链式调用

链式调用可以将多个步骤组合在一起：

```dart
import 'package:langchain4d/langchain4d.dart';

// 创建 LLM 链
final chain = LLMChain(
  llm: chatModel,
  prompt: PromptTemplateImpl(
    template: '请总结以下文本：{text}',
    inputVariables: ['text'],
  ),
);

// 执行链
final result = await chain.invoke({'text': '这是一段很长的文本...'});
print(result['text']);
```

### 5. 记忆管理

使用记忆来保存对话历史：

```dart
import 'package:langchain4d/langchain4d.dart';

// 创建记忆
final memory = ConversationBufferMemory();

// 保存上下文
await memory.saveContext(
  inputValues: {'input': '我的名字是张三'},
  outputValues: {'output': '好的，我记住了你的名字是张三'},
);

// 加载记忆变量
final memoryVariables = await memory.loadMemoryVariables({});
print(memoryVariables); // {'history': 'Human: 我的名字是张三\nAI: 好的，我记住了你的名字是张三'}
```

### 6. RAG（检索增强生成）

使用 RAG 来基于知识库回答问题：

```dart
import 'package:langchain4d/langchain4d.dart';
import 'package:langchain4d_local/langchain4d_local.dart';

// 1. 创建向量存储
final vectorStore = InMemoryVectorStore(
  embeddingModel: embeddingModel,
);

// 2. 添加文档
final documents = [
  Document(pageContent: 'LangChain4d 是一个 Dart 语言的 LLM 框架'),
  Document(pageContent: 'RAG 是检索增强生成的缩写'),
];
await vectorStore.addDocuments(documents);

// 3. 创建检索器
final retriever = VectorStoreRetriever(
  vectorStore: vectorStore,
  k: 2,
);

// 4. 创建 RAG 链
final ragChain = RetrievalQAChain(
  llm: chatModel,
  retriever: retriever,
);

// 5. 提问
final answer = await ragChain.invoke({
  'query': '什么是 LangChain4d？'
});
print(answer['result']);
```

### 7. 代理和工具

使用代理来执行复杂任务：

```dart
import 'package:langchain4d/langchain4d.dart';

// 1. 创建工具
final calculator = CalculatorTool();
final tools = [calculator];

// 2. 创建代理
final agent = ReActAgent(
  llm: chatModel,
  tools: tools,
);

// 3. 创建执行器
final executor = AgentExecutor(agent: agent);

// 4. 执行任务
final result = await executor.invoke({
  'input': '计算 123 + 456 的结果'
});
print(result['output']);
```

## 完整示例

查看 `examples/complete_example.dart` 获取完整的使用示例。

```bash
cd examples
dart pub get
dart run complete_example.dart
```

## 下一步

- 阅读 [核心概念文档](core_concepts.md) 了解详细概念
- 查看 [API 参考文档](api_reference.md) 了解所有 API
- 参考 [最佳实践](best_practices.md) 学习如何更好地使用框架
- 浏览 [示例集合](examples.md) 获取更多示例代码

## 常见问题

### Q: 如何切换不同的 LLM 提供商？

A: 只需更换 `ChatModel` 的实现即可，接口完全一致：

```dart
// 从 OpenAI 切换到 Ollama
final chatModel = OllamaChatModel(...); // 替换 OpenAIChatModel
// 其他代码无需修改
```

### Q: 如何处理 API 错误？

A: 使用 try-catch 捕获异常：

```dart
try {
  final response = await chatModel.generate(messages);
} on APIException catch (e) {
  print('API 错误: ${e.message}');
} on LangChainException catch (e) {
  print('LangChain 错误: ${e.message}');
}
```

### Q: 如何自定义工具？

A: 实现 `Tool` 接口：

```dart
class MyCustomTool implements Tool {
  @override
  String get name => 'my_tool';
  
  @override
  String get description => '我的自定义工具';
  
  @override
  Future<String> call(String input) async {
    // 实现工具逻辑
    return '结果';
  }
}
```

### Q: 如何在 Flutter 中使用？

A: LangChain4d 完全支持 Flutter，使用方法与 Dart VM 相同。注意在 Flutter 中使用本地向量存储时，需要使用 `path_provider` 获取文件路径。
