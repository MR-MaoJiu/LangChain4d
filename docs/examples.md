# LangChain4d 示例集合

本文档提供了各种使用场景的示例代码。

## 基础示例

### 1. 简单对话

```dart
import 'package:langchain4d/langchain4d.dart';
import 'package:langchain4d_ollama/langchain4d_ollama.dart';

void main() async {
  final chatModel = OllamaChatModel(
    baseUrl: 'http://127.0.0.1:11434',
    modelName: 'qwen3-vl:8b',
  );

  final response = await chatModel.generate([
    HumanMessage(content: '你好，请介绍一下你自己')
  ]);

  print('AI: ${response.content}');
}
```

### 2. 流式对话

```dart
import 'dart:io';
import 'package:langchain4d/langchain4d.dart';
import 'package:langchain4d_ollama/langchain4d_ollama.dart';

void main() async {
  final chatModel = OllamaChatModel(
    baseUrl: 'http://127.0.0.1:11434',
    modelName: 'qwen3-vl:8b',
  );

  print('用户: 请写一首关于春天的诗');
  print('AI: ');

  await for (final chunk in chatModel.stream([
    HumanMessage(content: '请写一首关于春天的诗')
  ])) {
    stdout.write(chunk.content);
  }
  print('');
}
```

### 3. 多轮对话

```dart
import 'package:langchain4d/langchain4d.dart';
import 'package:langchain4d_ollama/langchain4d_ollama.dart';

void main() async {
  final chatModel = OllamaChatModel(
    baseUrl: 'http://127.0.0.1:11434',
    modelName: 'qwen3-vl:8b',
  );

  final messages = <BaseMessage>[];

  // 第一轮
  messages.add(HumanMessage(content: '我的名字是张三'));
  var response = await chatModel.generate(messages);
  messages.add(response.message);
  print('AI: ${response.content}');

  // 第二轮
  messages.add(HumanMessage(content: '你还记得我的名字吗？'));
  response = await chatModel.generate(messages);
  print('AI: ${response.content}');
}
```

## 提示模板示例

### 1. 基础提示模板

```dart
import 'package:langchain4d/langchain4d.dart';

void main() {
  final prompt = PromptTemplateImpl(
    template: '请将以下文本翻译成{target_language}：{text}',
    inputVariables: ['target_language', 'text'],
  );

  final formatted = prompt.format({
    'target_language': '英语',
    'text': '你好，世界',
  });

  print(formatted);
  // 输出：请将以下文本翻译成英语：你好，世界
}
```

### 2. 聊天提示模板

```dart
import 'package:langchain4d/langchain4d.dart';

void main() {
  final chatPrompt = ChatPromptTemplate(
    messages: [
      SystemMessagePromptTemplate(
        prompt: PromptTemplateImpl(
          template: '你是一个{role}',
          inputVariables: ['role'],
        ),
      ),
      HumanMessagePromptTemplate(
        prompt: PromptTemplateImpl(
          template: '{input}',
          inputVariables: ['input'],
        ),
      ),
    ],
  );

  final messages = chatPrompt.formatMessages({
    'role': '专业的编程助手',
    'input': '如何创建一个类？',
  });

  for (final message in messages) {
    print('${message.runtimeType}: ${message.content}');
  }
}
```

## 链式调用示例

### 1. LLM 链

```dart
import 'package:langchain4d/langchain4d.dart';
import 'package:langchain4d_ollama/langchain4d_ollama.dart';

void main() async {
  final chatModel = OllamaChatModel(
    baseUrl: 'http://127.0.0.1:11434',
    modelName: 'qwen3-vl:8b',
  );

  final chain = LLMChain(
    llm: chatModel,
    prompt: PromptTemplateImpl(
      template: '请总结以下文本：{text}',
      inputVariables: ['text'],
    ),
  );

  final result = await chain.invoke({
    'text': '这是一段很长的文本，需要被总结...',
  });

  print(result['text']);
}
```

### 2. 顺序链

```dart
import 'package:langchain4d/langchain4d.dart';
import 'package:langchain4d_ollama/langchain4d_ollama.dart';

void main() async {
  final chatModel = OllamaChatModel(
    baseUrl: 'http://127.0.0.1:11434',
    modelName: 'qwen3-vl:8b',
  );

  // 第一个链：总结
  final summaryChain = LLMChain(
    llm: chatModel,
    prompt: PromptTemplateImpl(
      template: '总结：{text}',
      inputVariables: ['text'],
    ),
    outputKey: 'summary',
  );

  // 第二个链：翻译
  final translateChain = LLMChain(
    llm: chatModel,
    prompt: PromptTemplateImpl(
      template: '翻译成英语：{summary}',
      inputVariables: ['summary'],
    ),
  );

  // 组合成顺序链
  final sequentialChain = SequentialChain(chains: [
    summaryChain,
    translateChain,
  ]);

  final result = await sequentialChain.invoke({
    'text': '这是一段中文文本，需要先总结再翻译...',
  });

  print(result['text']);
}
```

## RAG 示例

### 1. 基础 RAG

```dart
import 'package:langchain4d/langchain4d.dart';
import 'package:langchain4d_ollama/langchain4d_ollama.dart';
import 'package:langchain4d_local/langchain4d_local.dart';

void main() async {
  // 1. 创建模型
  final chatModel = OllamaChatModel(
    baseUrl: 'http://127.0.0.1:11434',
    modelName: 'qwen3-vl:8b',
  );

  final embeddingModel = OllamaEmbeddingModel(
    baseUrl: 'http://127.0.0.1:11434',
    modelName: 'nomic-embed-text:latest',
  );

  // 2. 创建向量存储
  final vectorStore = InMemoryVectorStore(
    embeddingModel: embeddingModel,
  );

  // 3. 添加文档
  final documents = [
    Document(pageContent: 'LangChain4d 是一个 Dart 语言的 LLM 框架'),
    Document(pageContent: 'RAG 是检索增强生成的缩写'),
    Document(pageContent: '向量存储用于存储文档的嵌入向量'),
  ];

  await vectorStore.addDocuments(documents);

  // 4. 创建检索器
  final retriever = VectorStoreRetriever(
    vectorStore: vectorStore,
    k: 2,
  );

  // 5. 创建 RAG 链
  final ragChain = RetrievalQAChain(
    llm: chatModel,
    retriever: retriever,
  );

  // 6. 提问
  final answer = await ragChain.invoke({
    'query': '什么是 LangChain4d？',
  });

  print('问题: 什么是 LangChain4d？');
  print('答案: ${answer['result']}');
}
```

### 2. 使用 RAG 管道

```dart
import 'package:langchain4d/langchain4d.dart';
import 'package:langchain4d_ollama/langchain4d_ollama.dart';
import 'package:langchain4d_local/langchain4d_local.dart';

void main() async {
  final chatModel = OllamaChatModel(
    baseUrl: 'http://127.0.0.1:11434',
    modelName: 'qwen3-vl:8b',
  );

  final embeddingModel = OllamaEmbeddingModel(
    baseUrl: 'http://127.0.0.1:11434',
    modelName: 'nomic-embed-text:latest',
  );

  final vectorStore = InMemoryVectorStore(
    embeddingModel: embeddingModel,
  );

  // 创建 RAG 管道
  final pipeline = RAGPipeline(
    vectorStore: vectorStore,
    embeddingModel: embeddingModel,
    llm: chatModel,
  );

  // 添加文档
  await pipeline.addDocuments([
    Document(pageContent: '文档内容 1'),
    Document(pageContent: '文档内容 2'),
  ]);

  // 查询
  final answer = await pipeline.query('查询问题');
  print(answer);
}
```

## 记忆管理示例

### 1. 对话缓冲区记忆

```dart
import 'package:langchain4d/langchain4d.dart';
import 'package:langchain4d_ollama/langchain4d_ollama.dart';

void main() async {
  final chatModel = OllamaChatModel(
    baseUrl: 'http://127.0.0.1:11434',
    modelName: 'qwen3-vl:8b',
  );

  final memory = ConversationBufferMemory();

  // 第一轮对话
  await memory.saveContext(
    inputValues: {'input': '我的名字是张三'},
    outputValues: {'output': '好的，我记住了你的名字是张三'},
  );

  // 加载记忆
  final memoryVariables = await memory.loadMemoryVariables({});
  final history = memoryVariables['history'] as String;

  // 使用记忆进行对话
  final messages = [
    SystemMessage(content: '你是一个有用的助手'),
    ..._parseHistory(history),
    HumanMessage(content: '你还记得我的名字吗？'),
  ];

  final response = await chatModel.generate(messages);
  print('AI: ${response.content}');
}

List<BaseMessage> _parseHistory(String history) {
  // 解析历史记录为消息列表
  // 这里简化处理
  return [];
}
```

### 2. 对话摘要记忆

```dart
import 'package:langchain4d/langchain4d.dart';
import 'package:langchain4d_ollama/langchain4d_ollama.dart';

void main() async {
  final chatModel = OllamaChatModel(
    baseUrl: 'http://127.0.0.1:11434',
    modelName: 'qwen3-vl:8b',
  );

  final memory = ConversationSummaryMemory(
    llm: chatModel,
    maxTokenLimit: 1000,
  );

  // 保存多轮对话
  for (int i = 0; i < 10; i++) {
    await memory.saveContext(
      inputValues: {'input': '消息 $i'},
      outputValues: {'output': '响应 $i'},
    );
  }

  // 加载记忆（会自动生成摘要）
  final variables = await memory.loadMemoryVariables({});
  print('摘要: ${variables['history']}');
}
```

## 代理示例

### 1. 使用计算器工具

```dart
import 'package:langchain4d/langchain4d.dart';
import 'package:langchain4d_ollama/langchain4d_ollama.dart';

void main() async {
  final chatModel = OllamaChatModel(
    baseUrl: 'http://127.0.0.1:11434',
    modelName: 'qwen3-vl:8b',
  );

  // 创建工具
  final calculator = CalculatorTool();
  final tools = [calculator];

  // 创建代理
  final agent = ReActAgent(
    llm: chatModel,
    tools: tools,
  );

  // 创建执行器
  final executor = AgentExecutor(agent: agent);

  // 执行任务
  final result = await executor.invoke({
    'input': '计算 123 + 456 的结果',
  });

  print('输入: 计算 123 + 456 的结果');
  print('输出: ${result['output']}');
}
```

### 2. 使用多个工具

```dart
import 'package:langchain4d/langchain4d.dart';
import 'package:langchain4d_ollama/langchain4d_ollama.dart';

void main() async {
  final chatModel = OllamaChatModel(
    baseUrl: 'http://127.0.0.1:11434',
    modelName: 'qwen3-vl:8b',
  );

  // 创建多个工具
  final tools = [
    CalculatorTool(),
    SearchTool(),
  ];

  // 创建代理
  final agent = ReActAgent(
    llm: chatModel,
    tools: tools,
  );

  final executor = AgentExecutor(agent: agent);

  // 执行复杂任务
  final result = await executor.invoke({
    'input': '计算 100 * 50 的结果，然后搜索这个数字的含义',
  });

  print('输出: ${result['output']}');
}
```

## 文档处理示例

### 1. 文档加载和分割

```dart
import 'package:langchain4d/langchain4d.dart';

void main() async {
  // 加载文档
  final loader = TextLoader(filePath: 'document.txt');
  final documents = await loader.load();

  // 分割文档
  final splitter = RecursiveCharacterTextSplitter(
    chunkSize: 500,
    chunkOverlap: 50,
  );

  final chunks = await splitter.splitDocuments(documents);

  print('原始文档数: ${documents.length}');
  print('分割后块数: ${chunks.length}');
}
```

### 2. 文档嵌入和存储

```dart
import 'package:langchain4d/langchain4d.dart';
import 'package:langchain4d_ollama/langchain4d_ollama.dart';
import 'package:langchain4d_local/langchain4d_local.dart';

void main() async {
  final embeddingModel = OllamaEmbeddingModel(
    baseUrl: 'http://127.0.0.1:11434',
    modelName: 'nomic-embed-text:latest',
  );

  final vectorStore = InMemoryVectorStore(
    embeddingModel: embeddingModel,
  );

  // 加载和分割文档
  final loader = TextLoader(filePath: 'document.txt');
  final documents = await loader.load();

  final splitter = RecursiveCharacterTextSplitter(
    chunkSize: 500,
    chunkOverlap: 50,
  );

  final chunks = await splitter.splitDocuments(documents);

  // 添加到向量存储
  await vectorStore.addDocuments(chunks);

  // 搜索
  final results = await vectorStore.similaritySearch(
    query: '搜索查询',
    k: 5,
  );

  for (final result in results) {
    print('文档: ${result.pageContent}');
  }
}
```

## 回调示例

### 1. 使用回调处理器

```dart
import 'package:langchain4d/langchain4d.dart';
import 'package:langchain4d_ollama/langchain4d_ollama.dart';

void main() async {
  final chatModel = OllamaChatModel(
    baseUrl: 'http://127.0.0.1:11434',
    modelName: 'qwen3-vl:8b',
  );

  // 创建回调处理器
  final callback = StreamingStdOutCallbackHandler();
  final manager = CallbackManager();
  manager.addHandler(callback);

  // 在链中使用回调
  final chain = LLMChain(
    llm: chatModel,
    prompt: PromptTemplateImpl(
      template: 'Hello {name}!',
      inputVariables: ['name'],
    ),
    callbacks: manager,
  );

  await chain.invoke({'name': 'World'});
}
```

## 错误处理示例

### 1. 基本错误处理

```dart
import 'package:langchain4d/langchain4d.dart';
import 'package:langchain4d_ollama/langchain4d_ollama.dart';

void main() async {
  final chatModel = OllamaChatModel(
    baseUrl: 'http://127.0.0.1:11434',
    modelName: 'qwen3-vl:8b',
  );

  try {
    final response = await chatModel.generate([
      HumanMessage(content: 'Hello'),
    ]);
    print(response.content);
  } on APIException catch (e) {
    print('API 错误: ${e.message}');
    if (e.statusCode == 429) {
      print('速率限制，请稍后重试');
    }
  } on LangChainException catch (e) {
    print('LangChain 错误: ${e.message}');
  } catch (e) {
    print('未知错误: $e');
  }
}
```

### 2. 使用重试策略

```dart
import 'package:langchain4d/langchain4d.dart';
import 'package:langchain4d_ollama/langchain4d_ollama.dart';

void main() async {
  final chatModel = OllamaChatModel(
    baseUrl: 'http://127.0.0.1:11434',
    modelName: 'qwen3-vl:8b',
  );

  final retryPolicy = RetryPolicy(
    maxRetries: 3,
    backoffFactor: 2.0,
    retryableExceptions: [APIException],
  );

  try {
    final response = await retryPolicy.execute(() async {
      return await chatModel.generate([
        HumanMessage(content: 'Hello'),
      ]);
    });
    print(response.content);
  } catch (e) {
    print('重试失败: $e');
  }
}
```

## 完整示例

查看 `examples/complete_example.dart` 获取完整的综合示例，包括：

- 基础聊天对话
- 流式响应
- 文档处理和向量存储
- RAG（检索增强生成）
- 记忆管理
- 链式调用
- 代理和工具使用

运行完整示例：

```bash
cd examples
dart pub get
dart run complete_example.dart
```
