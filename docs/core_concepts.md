# LangChain4d 核心概念

本文档详细介绍了 LangChain4d 的核心概念和设计理念。

## 消息系统

### 消息类型

LangChain4d 使用消息对象来表示对话中的不同角色：

#### HumanMessage（用户消息）

表示用户输入的消息。

```dart
final message = HumanMessage(content: '你好');
```

#### AIMessage（AI 消息）

表示 AI 生成的消息。

```dart
final message = AIMessage(content: '你好！有什么可以帮助你的吗？');
```

#### SystemMessage（系统消息）

用于设置 AI 的行为和角色。

```dart
final message = SystemMessage(
  content: '你是一个专业的编程助手，擅长 Dart 语言。'
);
```

#### ToolMessage（工具消息）

表示工具执行的结果。

```dart
final message = ToolMessage(
  content: '计算结果：42',
  toolCallId: 'call_123',
);
```

### 消息组合

可以将多个消息组合成对话历史：

```dart
final messages = [
  SystemMessage(content: '你是一个有用的助手'),
  HumanMessage(content: '你好'),
  AIMessage(content: '你好！'),
  HumanMessage(content: '今天天气怎么样？'),
];
```

## 模型系统

### ChatModel（聊天模型）

聊天模型是 LangChain4d 的核心接口，用于生成文本响应。

#### 基本使用

```dart
final chatModel = OllamaChatModel(
  baseUrl: 'http://127.0.0.1:11434',
  modelName: 'qwen3-vl:8b',
);

final response = await chatModel.generate([
  HumanMessage(content: '你好')
]);
print(response.content);
```

#### 流式响应

```dart
await for (final chunk in chatModel.stream([
  HumanMessage(content: '请写一首诗')
])) {
  stdout.write(chunk.content);
}
```

#### 工具调用（函数调用）

某些模型支持工具调用功能：

```dart
final tools = [
  FunctionTool(
    name: 'get_weather',
    description: '获取天气信息',
    parameters: {
      'type': 'object',
      'properties': {
        'location': {'type': 'string', 'description': '城市名称'},
      },
      'required': ['location'],
    },
  ),
];

final response = await chatModel.generate(
  [HumanMessage(content: '北京今天天气怎么样？')],
  tools: tools,
);

// 检查是否有工具调用
if (response.message.toolCalls != null) {
  for (final toolCall in response.message.toolCalls!) {
    print('工具: ${toolCall.name}');
    print('参数: ${toolCall.arguments}');
  }
}
```

### EmbeddingModel（嵌入模型）

嵌入模型用于将文本转换为向量表示。

#### 基本使用

```dart
final embeddingModel = OllamaEmbeddingModel(
  baseUrl: 'http://127.0.0.1:11434',
  modelName: 'nomic-embed-text:latest',
);

// 嵌入单个文档
final embedding = await embeddingModel.embedDocument(
  Document(pageContent: 'Hello, world!')
);

// 批量嵌入
final embeddings = await embeddingModel.embedDocuments([
  Document(pageContent: 'Text 1'),
  Document(pageContent: 'Text 2'),
]);

// 嵌入查询
final queryEmbedding = await embeddingModel.embedQuery('search query');
```

## 向量存储

### VectorStore（向量存储）

向量存储用于存储和检索文档向量。

#### InMemoryVectorStore（内存向量存储）

适合小规模数据和测试：

```dart
final vectorStore = InMemoryVectorStore(
  embeddingModel: embeddingModel,
);

// 添加文档
await vectorStore.addDocuments([
  Document(pageContent: 'Document 1'),
  Document(pageContent: 'Document 2'),
]);

// 相似度搜索
final results = await vectorStore.similaritySearch(
  query: 'search query',
  k: 5,
);
```

#### FileVectorStore（文件向量存储）

适合持久化存储：

```dart
final vectorStore = FileVectorStore(
  embeddingModel: embeddingModel,
  filePath: '/path/to/vectors.json',
);

// 添加文档（会自动保存到文件）
await vectorStore.addDocuments(documents);

// 加载时自动从文件读取
```

### 相似度搜索

```dart
// 基本搜索
final results = await vectorStore.similaritySearch(
  query: 'search query',
  k: 5,
);

// 带分数的搜索
final resultsWithScore = await vectorStore.similaritySearchWithScore(
  query: 'search query',
  k: 5,
);

for (final result in resultsWithScore) {
  print('文档: ${result.document.pageContent}');
  print('相似度: ${result.score}');
}
```

## 提示模板

### PromptTemplate（提示模板）

提示模板用于格式化输入文本。

#### 基本使用

```dart
final prompt = PromptTemplateImpl(
  template: '请将以下文本翻译成{target_language}：{text}',
  inputVariables: ['target_language', 'text'],
);

final formatted = prompt.format({
  'target_language': '英语',
  'text': '你好，世界',
});
```

#### ChatPromptTemplate（聊天提示模板）

用于格式化聊天消息：

```dart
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
  'role': '编程助手',
  'input': '如何创建一个类？',
});
```

## 记忆管理

### Memory（记忆）

记忆用于保存和管理对话历史。

#### ConversationBufferMemory（对话缓冲区记忆）

保存完整的对话历史：

```dart
final memory = ConversationBufferMemory();

await memory.saveContext(
  inputValues: {'input': '我的名字是张三'},
  outputValues: {'output': '好的，我记住了'},
);

final variables = await memory.loadMemoryVariables({});
print(variables['history']);
```

#### ConversationSummaryMemory（对话摘要记忆）

使用 LLM 生成对话摘要，节省 token：

```dart
final memory = ConversationSummaryMemory(
  llm: chatModel,
  maxTokenLimit: 1000,
);

// 保存多次对话
for (int i = 0; i < 10; i++) {
  await memory.saveContext(
    inputValues: {'input': '消息 $i'},
    outputValues: {'output': '响应 $i'},
  );
}

// 加载记忆（会自动生成摘要）
final variables = await memory.loadMemoryVariables({});
```

## 链式调用

### Chain（链）

链用于将多个步骤组合在一起。

#### LLMChain（LLM 链）

最简单的链，将提示模板和 LLM 组合：

```dart
final chain = LLMChain(
  llm: chatModel,
  prompt: PromptTemplateImpl(
    template: '请总结：{text}',
    inputVariables: ['text'],
  ),
);

final result = await chain.invoke({'text': '长文本...'});
```

#### SequentialChain（顺序链）

将多个链按顺序执行：

```dart
final chain1 = LLMChain(
  llm: chatModel,
  prompt: PromptTemplateImpl(
    template: '总结：{text}',
    inputVariables: ['text'],
  ),
  outputKey: 'summary',
);

final chain2 = LLMChain(
  llm: chatModel,
  prompt: PromptTemplateImpl(
    template: '翻译成英语：{summary}',
    inputVariables: ['summary'],
  ),
);

final sequentialChain = SequentialChain(chains: [chain1, chain2]);

final result = await sequentialChain.invoke({
  'text': '这是一段中文文本',
});
```

#### RetrievalQAChain（检索问答链）

结合向量检索和 LLM 生成：

```dart
final retriever = VectorStoreRetriever(
  vectorStore: vectorStore,
  k: 3,
);

final chain = RetrievalQAChain(
  llm: chatModel,
  retriever: retriever,
);

final result = await chain.invoke({
  'query': '什么是 RAG？'
});
```

## RAG 系统

### RAGPipeline（RAG 管道）

RAG 管道提供了完整的检索增强生成流程：

```dart
final pipeline = RAGPipeline(
  vectorStore: vectorStore,
  embeddingModel: embeddingModel,
  llm: chatModel,
);

// 1. 添加文档
await pipeline.addDocuments([
  Document(pageContent: 'Document 1'),
  Document(pageContent: 'Document 2'),
]);

// 2. 查询
final result = await pipeline.query('search query');
```

### Retriever（检索器）

检索器用于从向量存储中检索相关文档：

```dart
final retriever = VectorStoreRetriever(
  vectorStore: vectorStore,
  k: 5,  // 返回前 5 个结果
);

final documents = await retriever.getRelevantDocuments('query');
```

## 代理系统

### Agent（代理）

代理可以自主决定使用哪些工具来完成任务。

#### ReActAgent（ReAct 代理）

ReAct 代理使用推理-行动循环：

```dart
final agent = ReActAgent(
  llm: chatModel,
  tools: [
    CalculatorTool(),
    SearchTool(),
  ],
);

final executor = AgentExecutor(agent: agent);

final result = await executor.invoke({
  'input': '计算 123 + 456，然后搜索这个数字的含义'
});
```

### AgentExecutor（代理执行器）

代理执行器负责执行代理的决策：

```dart
final executor = AgentExecutor(
  agent: agent,
  maxIterations: 10,  // 最大迭代次数
  verbose: true,      // 显示详细日志
);
```

## 工具系统

### Tool（工具）

工具是可以被代理调用的函数。

#### 内置工具

LangChain4d 提供了多个内置工具：

```dart
// 计算器工具
final calculator = CalculatorTool();
final result = await calculator.call('2 + 2');

// 搜索工具
final search = SearchTool();
final results = await search.call('Dart programming');

// 代码执行工具（谨慎使用）
final codeExecutor = CodeExecutionTool();
final output = await codeExecutor.call('print("Hello")');
```

#### 自定义工具

实现 `Tool` 接口创建自定义工具：

```dart
class WeatherTool implements Tool {
  @override
  String get name => 'get_weather';
  
  @override
  String get description => '获取指定城市的天气信息';
  
  @override
  Future<String> call(String input) async {
    // 实现天气查询逻辑
    return '晴天，25°C';
  }
  
  @override
  Map<String, dynamic> get inputSchema => {
    'type': 'object',
    'properties': {
      'city': {'type': 'string'},
    },
    'required': ['city'],
  };
}
```

### ToolRegistry（工具注册表）

工具注册表用于管理多个工具：

```dart
final registry = ToolRegistry();
registry.register(CalculatorTool());
registry.register(SearchTool());
registry.register(WeatherTool());

// 获取工具
final tool = registry.getTool('calculator');

// 列出所有工具
final allTools = registry.getAllTools();
```

## 回调系统

### CallbackHandler（回调处理器）

回调处理器用于监听链和代理的执行过程。

#### StreamingStdOutCallbackHandler

实时输出执行过程：

```dart
final callback = StreamingStdOutCallbackHandler();

final manager = CallbackManager();
manager.addHandler(callback);

// 在链中使用
final chain = LLMChain(
  llm: chatModel,
  prompt: prompt,
  callbacks: manager,
);
```

#### 自定义回调处理器

实现 `CallbackHandler` 接口：

```dart
class CustomCallbackHandler implements CallbackHandler {
  @override
  void onLLMStart(Map<String, dynamic> serialized) {
    print('LLM 开始');
  }
  
  @override
  void onLLMEnd(ChatResponse response) {
    print('LLM 结束');
  }
  
  // 实现其他回调方法...
}
```

## 错误处理

### 异常类型

LangChain4d 定义了多种异常类型：

```dart
try {
  final response = await chatModel.generate(messages);
} on APIException catch (e) {
  // API 调用错误
  print('API 错误: ${e.message}');
} on ValidationException catch (e) {
  // 验证错误
  print('验证错误: ${e.message}');
} on ConfigurationException catch (e) {
  // 配置错误
  print('配置错误: ${e.message}');
} on LangChainException catch (e) {
  // 其他 LangChain 错误
  print('LangChain 错误: ${e.message}');
}
```

### 重试策略

使用重试策略处理临时错误：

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
  print('重试失败: $e');
}
```

## 最佳实践

### 1. 使用类型安全

充分利用 Dart 的类型系统：

```dart
final chain = LLMChain(
  llm: chatModel,
  prompt: PromptTemplateImpl(
    template: '...',
    inputVariables: ['key1', 'key2'],  // 类型安全的变量列表
  ),
);
```

### 2. 异步处理

所有 I/O 操作都是异步的：

```dart
// 正确
final response = await chatModel.generate(messages);

// 错误
final response = chatModel.generate(messages);  // 返回 Future，需要 await
```

### 3. 错误处理

始终处理可能的错误：

```dart
try {
  final response = await chatModel.generate(messages);
} catch (e) {
  // 处理错误
}
```

### 4. 资源清理

使用完资源后及时清理：

```dart
final client = OllamaClient(...);
try {
  // 使用 client
} finally {
  client.close();
}
```

### 5. 流式处理

对于长文本，使用流式处理：

```dart
await for (final chunk in chatModel.stream(messages)) {
  // 实时处理
}
```
