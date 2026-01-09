# LangChain4d API 参考

本文档提供了 LangChain4d 的完整 API 参考。

## 核心模块 (langchain4d_core)

### ChatModel

聊天模型接口，用于生成文本响应。

#### 方法

##### `generate(List<BaseMessage> messages, {Map<String, dynamic>? options})`

生成响应。

**参数：**
- `messages`: 消息列表
- `options`: 可选参数

**返回：** `Future<ChatResponse>`

**示例：**
```dart
final response = await chatModel.generate([
  HumanMessage(content: 'Hello')
]);
```

##### `stream(List<BaseMessage> messages, {Map<String, dynamic>? options})`

流式生成响应。

**参数：**
- `messages`: 消息列表
- `options`: 可选参数

**返回：** `Stream<ChatResponse>`

**示例：**
```dart
await for (final chunk in chatModel.stream([
  HumanMessage(content: 'Hello')
])) {
  print(chunk.content);
}
```

##### `bindTools(List<FunctionTool> tools)`

绑定工具（函数调用）。

**参数：**
- `tools`: 工具列表

**返回：** `ChatModel`

**示例：**
```dart
final modelWithTools = chatModel.bindTools([
  FunctionTool(name: 'calculator', ...),
]);
```

### EmbeddingModel

嵌入模型接口，用于生成文本向量。

#### 方法

##### `embedDocument(Document document)`

嵌入单个文档。

**参数：**
- `document`: 文档对象

**返回：** `Future<Embedding>`

**示例：**
```dart
final embedding = await embeddingModel.embedDocument(
  Document(pageContent: 'Hello')
);
```

##### `embedDocuments(List<Document> documents)`

批量嵌入文档。

**参数：**
- `documents`: 文档列表

**返回：** `Future<List<Embedding>>`

**示例：**
```dart
final embeddings = await embeddingModel.embedDocuments([
  Document(pageContent: 'Text 1'),
  Document(pageContent: 'Text 2'),
]);
```

##### `embedQuery(String query)`

嵌入查询文本。

**参数：**
- `query`: 查询文本

**返回：** `Future<List<double>>`

**示例：**
```dart
final queryVector = await embeddingModel.embedQuery('search query');
```

### VectorStore

向量存储接口，用于存储和检索文档向量。

#### 方法

##### `addDocuments(List<Document> documents, {List<String>? ids})`

添加文档。

**参数：**
- `documents`: 文档列表
- `ids`: 可选的文档 ID 列表

**返回：** `Future<List<String>>` (文档 ID 列表)

**示例：**
```dart
final ids = await vectorStore.addDocuments([
  Document(pageContent: 'Document 1'),
]);
```

##### `similaritySearch(String query, {int k = 4})`

相似度搜索。

**参数：**
- `query`: 查询文本
- `k`: 返回结果数量

**返回：** `Future<List<Document>>`

**示例：**
```dart
final results = await vectorStore.similaritySearch(
  query: 'search query',
  k: 5,
);
```

##### `similaritySearchWithScore(String query, {int k = 4})`

带分数的相似度搜索。

**参数：**
- `query`: 查询文本
- `k`: 返回结果数量

**返回：** `Future<List<VectorStoreResult>>`

**示例：**
```dart
final results = await vectorStore.similaritySearchWithScore(
  query: 'search query',
  k: 5,
);
```

### Chain

链接口，用于组合多个处理步骤。

#### 方法

##### `invoke(ChainInput input)`

执行链。

**参数：**
- `input`: 输入数据

**返回：** `Future<ChainOutput>`

**示例：**
```dart
final result = await chain.invoke({'text': 'input'});
```

##### `stream(ChainInput input)`

流式执行链。

**参数：**
- `input`: 输入数据

**返回：** `Stream<ChainOutput>`

**示例：**
```dart
await for (final chunk in chain.stream({'text': 'input'})) {
  print(chunk['text']);
}
```

##### `batch(List<ChainInput> inputs)`

批量执行链。

**参数：**
- `inputs`: 输入数据列表

**返回：** `Future<List<ChainOutput>>`

**示例：**
```dart
final results = await chain.batch([
  {'text': 'input1'},
  {'text': 'input2'},
]);
```

### Agent

代理接口，用于自主执行任务。

#### 方法

##### `execute(AgentInput input)`

执行代理任务。

**参数：**
- `input`: 输入数据

**返回：** `Future<AgentOutput>`

**示例：**
```dart
final result = await agent.execute({'input': 'task'});
```

### Tool

工具接口，用于执行特定功能。

#### 属性

- `name`: 工具名称
- `description`: 工具描述
- `inputSchema`: 输入模式（JSON Schema）

#### 方法

##### `call(String input)`

执行工具。

**参数：**
- `input`: 输入（JSON 字符串）

**返回：** `Future<String>` (输出 JSON 字符串)

**示例：**
```dart
final result = await tool.call('{"x": 1, "y": 2}');
```

### Memory

记忆接口，用于保存和管理对话历史。

#### 方法

##### `saveContext({required Map<String, dynamic> inputValues, required Map<String, dynamic> outputValues})`

保存上下文。

**参数：**
- `inputValues`: 输入值
- `outputValues`: 输出值

**返回：** `Future<void>`

**示例：**
```dart
await memory.saveContext(
  inputValues: {'input': 'Hello'},
  outputValues: {'output': 'Hi'},
);
```

##### `loadMemoryVariables(Map<String, dynamic> inputs)`

加载记忆变量。

**参数：**
- `inputs`: 输入数据

**返回：** `Future<Map<String, dynamic>>`

**示例：**
```dart
final variables = await memory.loadMemoryVariables({});
```

##### `clear()`

清空记忆。

**返回：** `Future<void>`

**示例：**
```dart
await memory.clear();
```

### PromptTemplate

提示模板接口，用于格式化提示文本。

#### 属性

- `inputVariables`: 输入变量列表

#### 方法

##### `format(Map<String, dynamic> values)`

格式化提示。

**参数：**
- `values`: 变量值

**返回：** `String`

**示例：**
```dart
final formatted = prompt.format({'name': 'World'});
```

## 主模块 (langchain4d)

### LLMChain

LLM 链实现。

#### 构造函数

```dart
LLMChain({
  required ChatModel llm,
  required PromptTemplate prompt,
  String outputKey = 'text',
})
```

**参数：**
- `llm`: LLM 模型
- `prompt`: 提示模板
- `outputKey`: 输出键名

**示例：**
```dart
final chain = LLMChain(
  llm: chatModel,
  prompt: PromptTemplateImpl(
    template: 'Hello {name}!',
    inputVariables: ['name'],
  ),
);
```

### SequentialChain

顺序链实现。

#### 构造函数

```dart
SequentialChain({
  required List<Chain> chains,
})
```

**参数：**
- `chains`: 链列表

**示例：**
```dart
final chain = SequentialChain(chains: [chain1, chain2]);
```

### RetrievalQAChain

检索问答链实现。

#### 构造函数

```dart
RetrievalQAChain({
  required ChatModel llm,
  required Retriever retriever,
  PromptTemplate? prompt,
})
```

**参数：**
- `llm`: LLM 模型
- `retriever`: 检索器
- `prompt`: 可选的提示模板

**示例：**
```dart
final chain = RetrievalQAChain(
  llm: chatModel,
  retriever: retriever,
);
```

### ReActAgent

ReAct 代理实现。

#### 构造函数

```dart
ReActAgent({
  required ChatModel llm,
  required List<Tool> tools,
})
```

**参数：**
- `llm`: LLM 模型
- `tools`: 工具列表

**示例：**
```dart
final agent = ReActAgent(
  llm: chatModel,
  tools: [CalculatorTool(), SearchTool()],
);
```

### ConversationBufferMemory

对话缓冲区记忆实现。

#### 构造函数

```dart
ConversationBufferMemory({
  String memoryKey = 'history',
  String inputKey = 'input',
  String outputKey = 'output',
})
```

**参数：**
- `memoryKey`: 记忆键名
- `inputKey`: 输入键名
- `outputKey`: 输出键名

**示例：**
```dart
final memory = ConversationBufferMemory();
```

### ConversationSummaryMemory

对话摘要记忆实现。

#### 构造函数

```dart
ConversationSummaryMemory({
  required ChatModel llm,
  String memoryKey = 'history',
  String inputKey = 'input',
  String outputKey = 'output',
  int maxTokenLimit = 2000,
})
```

**参数：**
- `llm`: LLM 模型（用于生成摘要）
- `memoryKey`: 记忆键名
- `inputKey`: 输入键名
- `outputKey`: 输出键名
- `maxTokenLimit`: 最大 token 限制

**示例：**
```dart
final memory = ConversationSummaryMemory(
  llm: chatModel,
  maxTokenLimit: 1000,
);
```

### RAGPipeline

RAG 管道实现。

#### 构造函数

```dart
RAGPipeline({
  required VectorStore vectorStore,
  required EmbeddingModel embeddingModel,
  required ChatModel llm,
})
```

**参数：**
- `vectorStore`: 向量存储
- `embeddingModel`: 嵌入模型
- `llm`: LLM 模型

**示例：**
```dart
final pipeline = RAGPipeline(
  vectorStore: vectorStore,
  embeddingModel: embeddingModel,
  llm: chatModel,
);
```

#### 方法

##### `addDocuments(List<Document> documents)`

添加文档到管道。

**参数：**
- `documents`: 文档列表

**返回：** `Future<void>`

**示例：**
```dart
await pipeline.addDocuments([
  Document(pageContent: 'Document 1'),
]);
```

##### `query(String query)`

查询管道。

**参数：**
- `query`: 查询文本

**返回：** `Future<String>`

**示例：**
```dart
final answer = await pipeline.query('What is RAG?');
```

## OpenAI 集成 (langchain4d_openai)

### OpenAIChatModel

OpenAI 聊天模型实现。

#### 构造函数

```dart
OpenAIChatModel({
  required String apiKey,
  String model = 'gpt-3.5-turbo',
  double? temperature,
  int? maxTokens,
  String? baseUrl,
  http.Client? client,
})
```

**参数：**
- `apiKey`: API 密钥
- `model`: 模型名称
- `temperature`: 温度参数
- `maxTokens`: 最大 token 数
- `baseUrl`: 基础 URL（可选，用于自定义端点）
- `client`: HTTP 客户端（可选）

**示例：**
```dart
final chatModel = OpenAIChatModel(
  apiKey: 'your-api-key',
  model: OpenAIModels.gpt4,
  temperature: 0.7,
);
```

### OpenAIEmbeddingModel

OpenAI 嵌入模型实现。

#### 构造函数

```dart
OpenAIEmbeddingModel({
  required String apiKey,
  String model = 'text-embedding-ada-002',
  String? baseUrl,
  http.Client? client,
})
```

**参数：**
- `apiKey`: API 密钥
- `model`: 模型名称
- `baseUrl`: 基础 URL（可选）
- `client`: HTTP 客户端（可选）

**示例：**
```dart
final embeddingModel = OpenAIEmbeddingModel(
  apiKey: 'your-api-key',
);
```

## Ollama 集成 (langchain4d_ollama)

### OllamaChatModel

Ollama 聊天模型实现。

#### 构造函数

```dart
OllamaChatModel({
  required String baseUrl,
  required String modelName,
  double? temperature,
  double? topP,
  int? topK,
  OllamaClient? client,
})
```

**参数：**
- `baseUrl`: Ollama 服务器地址
- `modelName`: 模型名称
- `temperature`: 温度参数
- `topP`: Top-p 参数
- `topK`: Top-k 参数
- `client`: Ollama 客户端（可选）

**示例：**
```dart
final chatModel = OllamaChatModel(
  baseUrl: 'http://127.0.0.1:11434',
  modelName: 'qwen3-vl:8b',
);
```

### OllamaEmbeddingModel

Ollama 嵌入模型实现。

#### 构造函数

```dart
OllamaEmbeddingModel({
  required String baseUrl,
  required String modelName,
  OllamaClient? client,
})
```

**参数：**
- `baseUrl`: Ollama 服务器地址
- `modelName`: 模型名称
- `client`: Ollama 客户端（可选）

**示例：**
```dart
final embeddingModel = OllamaEmbeddingModel(
  baseUrl: 'http://127.0.0.1:11434',
  modelName: 'nomic-embed-text:latest',
);
```

## 本地向量存储 (langchain4d_local)

### InMemoryVectorStore

内存向量存储实现。

#### 构造函数

```dart
InMemoryVectorStore({
  required EmbeddingModel embeddingModel,
})
```

**参数：**
- `embeddingModel`: 嵌入模型

**示例：**
```dart
final vectorStore = InMemoryVectorStore(
  embeddingModel: embeddingModel,
);
```

### FileVectorStore

文件向量存储实现。

#### 构造函数

```dart
FileVectorStore({
  required EmbeddingModel embeddingModel,
  required String filePath,
})
```

**参数：**
- `embeddingModel`: 嵌入模型
- `filePath`: 文件路径

**示例：**
```dart
final vectorStore = FileVectorStore(
  embeddingModel: embeddingModel,
  filePath: '/path/to/vectors.json',
);
```

## 内置工具

### CalculatorTool

计算器工具。

#### 构造函数

```dart
CalculatorTool()
```

**示例：**
```dart
final calculator = CalculatorTool();
final result = await calculator.call('2 + 2 * 3');
```

### SearchTool

搜索工具（使用 DuckDuckGo）。

#### 构造函数

```dart
SearchTool()
```

**示例：**
```dart
final search = SearchTool();
final results = await search.call('Dart programming language');
```

### CodeExecutionTool

代码执行工具（执行 Dart 代码）。

#### 构造函数

```dart
CodeExecutionTool()
```

**警告：** 此工具可以执行任意代码，请谨慎使用。

**示例：**
```dart
final executor = CodeExecutionTool();
final output = await executor.call('print("Hello")');
```

## 异常类型

### LangChainException

所有 LangChain4d 异常的基类。

### APIException

API 调用异常。

**属性：**
- `message`: 错误消息
- `statusCode`: HTTP 状态码（如果适用）

### ValidationException

验证异常。

### ConfigurationException

配置异常。
