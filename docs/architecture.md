# LangChain4d 架构设计文档

## 概述

LangChain4d 是一个模块化的 Dart 语言 LLM 应用开发框架，采用分层架构设计，提供统一的 API 接口和丰富的功能模块。

## 架构层次

```
┌─────────────────────────────────────────────────────────┐
│                    应用层 (Application)                   │
│              (用户代码、示例、集成应用)                    │
└─────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────┐
│                   主模块层 (langchain4d)                  │
│  Chains | Agents | RAG | Memory | Prompts | Tools      │
└─────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────┐
│                 核心抽象层 (langchain4d_core)             │
│    ChatModel | EmbeddingModel | VectorStore | Chain     │
│    Agent | Tool | Memory | PromptTemplate | Callback    │
└─────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────┐
│                 集成层 (Integration Modules)              │
│  OpenAI | Ollama | Local | Enterprise | Vector Stores   │
└─────────────────────────────────────────────────────────┘
```

## 核心模块

### 1. langchain4d_core

核心抽象层，定义了所有基础接口和数据结构。

#### 核心接口

- **ChatModel**: 聊天模型抽象接口
  - `generate()`: 生成响应
  - `stream()`: 流式生成响应
  - `bindTools()`: 绑定工具（函数调用）

- **EmbeddingModel**: 嵌入模型抽象接口
  - `embedDocument()`: 嵌入单个文档
  - `embedDocuments()`: 批量嵌入文档
  - `embedQuery()`: 嵌入查询文本

- **VectorStore**: 向量存储抽象接口
  - `addDocuments()`: 添加文档
  - `similaritySearch()`: 相似度搜索
  - `similaritySearchWithScore()`: 带分数的相似度搜索

- **Chain**: 链式调用抽象接口
  - `invoke()`: 执行链
  - `stream()`: 流式执行
  - `batch()`: 批量执行

- **Agent**: 代理抽象接口
  - `execute()`: 执行代理任务
  - `plan()`: 制定计划

- **Tool**: 工具抽象接口
  - `call()`: 执行工具
  - `name`: 工具名称
  - `description`: 工具描述

- **Memory**: 记忆抽象接口
  - `saveContext()`: 保存上下文
  - `loadMemoryVariables()`: 加载记忆变量
  - `clear()`: 清空记忆

- **PromptTemplate**: 提示模板抽象接口
  - `format()`: 格式化提示
  - `inputVariables`: 输入变量列表

- **CallbackHandler**: 回调处理器抽象接口
  - `onLLMStart()`: LLM 开始
  - `onLLMEnd()`: LLM 结束
  - `onChainStart()`: 链开始
  - `onChainEnd()`: 链结束
  - `onToolStart()`: 工具开始
  - `onToolEnd()`: 工具结束
  - `onAgentAction()`: 代理动作
  - `onAgentFinish()`: 代理完成

#### 基础数据结构

- **Document**: 文档对象
  - `pageContent`: 文档内容
  - `metadata`: 元数据

- **BaseMessage**: 消息基类
  - `HumanMessage`: 用户消息
  - `AIMessage`: AI 消息
  - `SystemMessage`: 系统消息
  - `ToolMessage`: 工具消息

- **Embedding**: 嵌入向量
  - `values`: 向量值列表
  - `metadata`: 元数据

### 2. langchain4d

主模块，实现了核心功能组件。

#### 文档处理

- **DocumentLoader**: 文档加载器
  - `TextLoader`: 文本文件加载器

- **TextSplitter**: 文本分割器
  - `RecursiveCharacterTextSplitter`: 递归字符分割器

#### 提示模板

- **PromptTemplateImpl**: 基础提示模板实现
- **ChatPromptTemplate**: 聊天提示模板

#### 记忆管理

- **ConversationBufferMemory**: 对话缓冲区记忆
- **ConversationSummaryMemory**: 对话摘要记忆

#### 链式调用

- **LLMChain**: LLM 链
- **SequentialChain**: 顺序链
- **RetrievalQAChain**: 检索问答链

#### RAG 系统

- **RAGPipeline**: RAG 管道
- **Retriever**: 检索器接口
  - `VectorStoreRetriever`: 向量存储检索器

#### 代理系统

- **ReActAgent**: ReAct 代理
- **AgentExecutor**: 代理执行器

#### 工具系统

- **ToolRegistry**: 工具注册表
- **BuiltinTools**: 内置工具
  - `CalculatorTool`: 计算器工具
  - `SearchTool`: 搜索工具
  - `CodeExecutionTool`: 代码执行工具

#### 回调系统

- **CallbackManager**: 回调管理器
- **StreamingStdOutCallbackHandler**: 流式标准输出回调处理器

### 3. 集成模块

#### langchain4d_openai

OpenAI 集成模块，提供 GPT 模型和嵌入模型支持。

- **OpenAIChatModel**: OpenAI 聊天模型
  - 支持 GPT-3.5、GPT-4 等模型
  - 支持流式响应
  - 支持函数调用（工具调用）
  - 支持多模态输入

- **OpenAIEmbeddingModel**: OpenAI 嵌入模型
  - 支持 text-embedding-ada-002 等模型

#### langchain4d_ollama

Ollama 集成模块，支持本地运行的 Ollama 服务。

- **OllamaChatModel**: Ollama 聊天模型
- **OllamaEmbeddingModel**: Ollama 嵌入模型

#### langchain4d_local

本地向量存储模块。

- **InMemoryVectorStore**: 内存向量存储
- **FileVectorStore**: 文件向量存储

#### langchain4d_enterprise

企业级功能模块。

- **MetricsCollector**: 指标收集器
- **StructuredLogger**: 结构化日志记录器
- **RateLimiter**: 速率限制器
- **QuotaManager**: 配额管理器
- **EncryptionService**: 加密服务

## 设计原则

### 1. 统一接口

所有 LLM 提供商和向量数据库都实现相同的接口，使得切换提供商变得简单。

```dart
// 使用 OpenAI
final chatModel = OpenAIChatModel(apiKey: '...');

// 切换到 Ollama
final chatModel = OllamaChatModel(
  baseUrl: 'http://127.0.0.1:11434',
  modelName: 'qwen3-vl:8b',
);

// 代码无需修改，接口完全一致
final response = await chatModel.generate([...]);
```

### 2. 模块化设计

每个功能模块都是独立的包，可以按需引入。

```yaml
dependencies:
  langchain4d_core: ^0.1.0
  langchain4d: ^0.1.0
  langchain4d_openai: ^0.1.0  # 可选
  langchain4d_ollama: ^0.1.0   # 可选
```

### 3. 异步优先

所有 I/O 操作都是异步的，使用 `Future` 和 `Stream`。

```dart
// 同步调用
final response = await chatModel.generate(messages);

// 流式调用
await for (final chunk in chatModel.stream(messages)) {
  print(chunk.content);
}
```

### 4. 类型安全

充分利用 Dart 的类型系统，提供强类型支持。

```dart
final chain = LLMChain(
  llm: chatModel,
  prompt: PromptTemplateImpl(
    template: 'Hello {name}!',
    inputVariables: ['name'],  // 类型安全的输入变量
  ),
);

final result = await chain.invoke({'name': 'World'});
```

### 5. 可扩展性

通过接口和抽象类，用户可以轻松扩展功能。

```dart
// 自定义工具
class CustomTool implements Tool {
  @override
  String get name => 'custom_tool';
  
  @override
  String get description => 'Custom tool description';
  
  @override
  Future<String> call(String input) async {
    // 自定义实现
  }
}
```

## 数据流

### 1. 基础聊天流程

```
用户输入 → HumanMessage → ChatModel.generate() 
→ ChatResponse → AIMessage → 用户输出
```

### 2. RAG 流程

```
查询 → EmbeddingModel.embedQuery() → 查询向量
→ VectorStore.similaritySearch() → 相关文档
→ PromptTemplate.format() → 增强提示
→ ChatModel.generate() → 最终答案
```

### 3. 代理流程

```
用户输入 → Agent.execute() → LLM 生成响应
→ 解析动作 → Tool.call() → 观察结果
→ 更新上下文 → 继续或返回最终答案
```

### 4. 链式调用流程

```
输入 → Chain1.invoke() → 输出1
→ Chain2.invoke(输出1) → 输出2
→ Chain3.invoke(输出2) → 最终输出
```

## 错误处理

### 异常层次

```
LangChainException (基类)
├── APIException (API 调用异常)
├── ValidationException (验证异常)
└── ConfigurationException (配置异常)
```

### 重试机制

```dart
final retryPolicy = RetryPolicy(
  maxRetries: 3,
  backoffFactor: 2.0,
  retryableExceptions: [APIException],
);
```

## 性能优化

### 1. 批量操作

```dart
// 批量嵌入
final embeddings = await embeddingModel.embedDocuments(documents);

// 批量执行链
final results = await chain.batch(inputs);
```

### 2. 流式处理

```dart
// 流式响应，减少延迟
await for (final chunk in chatModel.stream(messages)) {
  // 实时处理
}
```

### 3. 连接池

HTTP 客户端使用连接池复用连接，减少开销。

### 4. 缓存机制

向量存储可以缓存常用查询结果。

## 安全性

### 1. API 密钥管理

```dart
// 从环境变量读取
final apiKey = Platform.environment['OPENAI_API_KEY'];
```

### 2. 输入验证

所有输入都经过验证，防止注入攻击。

### 3. 速率限制

企业模块提供速率限制功能。

### 4. 加密存储

企业模块提供加密服务，保护敏感数据。

## 测试策略

### 1. 单元测试

每个模块都有对应的单元测试。

### 2. 集成测试

测试模块之间的集成。

### 3. Mock 服务

提供 Mock 服务用于测试。

## 未来扩展

### 计划中的功能

1. 更多 LLM 提供商支持（Anthropic、Google 等）
2. 更多向量数据库支持（Pinecone、Chroma、Weaviate 等）
3. 更多记忆类型（TokenBuffer、SummaryBuffer 等）
4. 更多链类型（RouterChain、MapReduceChain 等）
5. 更多代理类型（PlanAndExecuteAgent、ToolCallingAgent 等）
6. Flutter 特定优化
7. WebSocket 支持
8. 分布式部署支持
