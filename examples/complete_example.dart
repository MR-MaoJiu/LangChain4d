/// LangChain4d 完整流程示例
/// 
/// 本示例展示了 LangChain4d 的主要功能：
/// 1. 基础聊天对话
/// 2. 文档加载和向量存储
/// 3. RAG（检索增强生成）
/// 4. 代理和工具使用
/// 5. 记忆管理
/// 6. 链式调用

import 'dart:io';
import 'package:langchain4d/langchain4d.dart';
import 'package:langchain4d_ollama/langchain4d_ollama.dart';
import 'package:langchain4d_local/langchain4d_local.dart';

// Ollama 配置
const String ollamaBaseUrl = 'http://127.0.0.1:11434';
const String chatModelName = 'qwen3-vl:8b';
const String embeddingModelName = 'nomic-embed-text:latest';

void main() async {

  print('=' * 60);
  print('LangChain4d 完整流程示例');
  print('=' * 60);
  print('');

  // ============================================
  // 1. 基础聊天对话
  // ============================================
  print('【1. 基础聊天对话】');
  print('-' * 60);
  await basicChatExample();
  print('');

  // ============================================
  // 2. 流式响应
  // ============================================
  print('【2. 流式响应】');
  print('-' * 60);
  await streamingExample();
  print('');

  // ============================================
  // 3. 文档处理和向量存储
  // ============================================
  print('【3. 文档处理和向量存储】');
  print('-' * 60);
  await documentProcessingExample();
  print('');

  // ============================================
  // 4. RAG（检索增强生成）
  // ============================================
  print('【4. RAG（检索增强生成）】');
  print('-' * 60);
  await ragExample();
  print('');

  // ============================================
  // 5. 记忆管理
  // ============================================
  print('【5. 记忆管理】');
  print('-' * 60);
  await memoryExample();
  print('');

  // ============================================
  // 6. 链式调用
  // ============================================
  print('【6. 链式调用】');
  print('-' * 60);
  await chainExample();
  print('');

  // ============================================
  // 7. 代理和工具
  // ============================================
  print('【7. 代理和工具使用】');
  print('-' * 60);
  await agentExample();
  print('');

  print('=' * 60);
  print('所有示例执行完成！');
  print('=' * 60);
}

/// 1. 基础聊天对话示例
Future<void> basicChatExample() async {
  final chatModel = OllamaChatModel(
    baseUrl: ollamaBaseUrl,
    modelName: chatModelName,
    temperature: 0.7,
  );

  final messages = [
    SystemMessage(content: '你是一个友好的AI助手，用简洁明了的方式回答问题。'),
    HumanMessage(content: '请用一句话介绍什么是人工智能？'),
  ];

  print('用户: ${messages.last.content}');
  final response = await chatModel.generate(messages);
  print('AI: ${response.content}');
  if (response.metadata.isNotEmpty) {
    print('元数据: ${response.metadata}');
  }
}

/// 2. 流式响应示例
Future<void> streamingExample() async {
  final chatModel = OllamaChatModel(
    baseUrl: ollamaBaseUrl,
    modelName: chatModelName,
  );

  final messages = [
    HumanMessage(content: '请数数从1到5，每个数字一行。'),
  ];

  print('用户: ${messages.first.content}');
  print('AI: ');

  String fullResponse = '';
  await for (final response in chatModel.stream(messages)) {
    final content = response.content;
    if (content.isNotEmpty) {
      stdout.write(content);
      fullResponse += content;
    }
  }
  print('');
}

/// 3. 文档处理和向量存储示例
Future<void> documentProcessingExample() async {
  // 创建嵌入模型
  final embeddingModel = OllamaEmbeddingModel(
    baseUrl: ollamaBaseUrl,
    modelName: embeddingModelName,
  );

  // 创建向量存储
  final vectorStore = InMemoryVectorStore();

  // 准备文档
  final documents = [
    Document(
      content: 'LangChain4d 是一个用于 Dart 语言的 LLM 应用开发框架。',
      metadata: {'source': 'doc1', 'topic': '框架介绍'},
    ),
    Document(
      content: '它提供了统一的 API 接口，支持多种 LLM 提供商。',
      metadata: {'source': 'doc2', 'topic': 'API'},
    ),
    Document(
      content: 'RAG（检索增强生成）是 LangChain4d 的核心功能之一。',
      metadata: {'source': 'doc3', 'topic': 'RAG'},
    ),
  ];

  // 生成嵌入向量
  print('正在生成嵌入向量...');
  final texts = documents.map((d) => d.content).toList();
  final embeddings = await embeddingModel.embedBatch(texts);

  // 存储到向量数据库
  print('正在存储到向量数据库...');
  final ids = await vectorStore.addDocuments(
    documents: documents,
    embeddings: embeddings,
  );
  print('已存储 ${ids.length} 个文档');

  // 搜索相似文档
  print('\n搜索查询: "什么是 RAG"');
  final queryEmbedding = await embeddingModel.embed('什么是 RAG');
  final results = await vectorStore.similaritySearch(
    queryEmbedding: queryEmbedding,
    k: 2,
  );

  print('找到 ${results.length} 个相关文档:');
  for (int i = 0; i < results.length; i++) {
    final score = results[i].score;
    final content = results[i].document.content;
    print('  ${i + 1}. [相似度: ${score.toStringAsFixed(3)}] $content');
  }
}

/// 4. RAG 示例
Future<void> ragExample() async {
  // 创建模型
  final chatModel = OllamaChatModel(
    baseUrl: ollamaBaseUrl,
    modelName: chatModelName,
  );
  final embeddingModel = OllamaEmbeddingModel(
    baseUrl: ollamaBaseUrl,
    modelName: embeddingModelName,
  );

  // 创建向量存储
  final vectorStore = InMemoryVectorStore();

  // 准备知识库文档
  final knowledgeBase = [
    'LangChain4d 支持多种 LLM 提供商，包括 OpenAI、Anthropic、Google 等。',
    '向量存储用于存储文档的嵌入向量，支持相似度搜索。',
    'RAG 通过检索相关文档来增强 LLM 的生成能力。',
    '代理（Agent）可以根据用户需求动态选择和使用工具。',
    '链（Chain）可以将多个组件组合成复杂的工作流。',
  ];

  // 创建文档加载器（这里使用内存数据）
  final documents = knowledgeBase.map((text) {
    return Document(
      content: text,
      metadata: {'source': 'knowledge_base'},
    );
  }).toList();

  // 创建文本分割器
  final splitter = RecursiveCharacterTextSplitter(
    chunkSize: 200,
    chunkOverlap: 50,
  );

  // 分割文档
  final splitDocs = splitter.splitDocuments(documents);
  print('文档已分割为 ${splitDocs.length} 个块');

  // 生成嵌入并存储
  print('正在生成嵌入向量并存储...');
  final texts = splitDocs.map((d) => d.content).toList();
  final embeddings = await embeddingModel.embedBatch(texts);
  await vectorStore.addDocuments(
    documents: splitDocs,
    embeddings: embeddings,
  );

  // 创建 RAG 管道
  final rag = RAGPipeline(
    documentLoader: _MemoryDocumentLoader(splitDocs),
    textSplitter: splitter,
    embeddingModel: embeddingModel,
    vectorStore: vectorStore,
    llm: chatModel,
  );

  // 查询
  final question = 'LangChain4d 支持哪些功能？';
  print('\n问题: $question');
  print('正在生成答案...');
  final answer = await rag.query(question);
  print('答案: $answer');
}

/// 5. 记忆管理示例
Future<void> memoryExample() async {
  final chatModel = OllamaChatModel(
    baseUrl: ollamaBaseUrl,
    modelName: chatModelName,
  );

  // 创建记忆
  final memory = ConversationBufferMemory();

  // 第一轮对话
  print('第一轮对话:');
  final input1 = '我的名字是MaoJiu';
  print('用户: $input1');
  
  final response1 = await chatModel.generate([
    ...await _getMemoryMessages(memory),
    HumanMessage(content: input1),
  ]);
  print('AI: ${response1.content}');

  await memory.saveContext(
    inputs: {'input': input1},
    outputs: {'output': response1.content},
  );

  // 第二轮对话（使用记忆）
  print('\n第二轮对话（使用记忆）:');
  final input2 = '我刚才说我叫什么名字？';
  print('用户: $input2');
  
  final response2 = await chatModel.generate([
    ...await _getMemoryMessages(memory),
    HumanMessage(content: input2),
  ]);
  print('AI: ${response2.content}');

  await memory.saveContext(
    inputs: {'input': input2},
    outputs: {'output': response2.content},
  );
}

/// 6. 链式调用示例
Future<void> chainExample() async {
  final chatModel = OllamaChatModel(
    baseUrl: ollamaBaseUrl,
    modelName: chatModelName,
  );

  // 创建提示模板
  final prompt = PromptTemplateImpl(
    template: '将以下文本翻译成英文：{{text}}',
    inputVariables: ['text'],
  );

  // 创建 LLM 链
  final chain = LLMChain(
    llm: chatModel,
    prompt: prompt,
  );

  // 执行链
  print('输入: 来一份火鸡面');
  final result = await chain.invoke({'text': '来一份火鸡面'});
  print('输出: ${result['text']}');

  // 顺序链示例
  print('\n顺序链示例:');
  final prompt1 = PromptTemplateImpl(
    template: '将以下数字加1：{{number}}',
    inputVariables: ['number'],
  );
  final prompt2 = PromptTemplateImpl(
    template: '将以下数字乘以2：{{text}}',
    inputVariables: ['text'],
  );

  final chain1 = LLMChain(llm: chatModel, prompt: prompt1);
  final chain2 = LLMChain(llm: chatModel, prompt: prompt2);

  final sequentialChain = SequentialChain(chains: [chain1, chain2]);
  final result2 = await sequentialChain.invoke({'number': '5'});
  print('输入: 5');
  print('最终输出: ${result2['text']}');
}

/// 7. 代理和工具示例
Future<void> agentExample() async {
  final chatModel = OllamaChatModel(
    baseUrl: ollamaBaseUrl,
    modelName: chatModelName,
  );

  // 创建工具
  final calculator = CalculatorTool();
  final search = SearchTool();

  // 创建工具注册表
  final toolRegistry = ToolRegistry();
  toolRegistry.register(calculator);
  toolRegistry.register(search);

  // 创建 ReAct 代理
  final agent = ReActAgent(
    llm: chatModel,
    tools: [calculator, search],
  );

  // 创建代理执行器
  final executor = AgentExecutor(
    agent: agent,
    toolRegistry: toolRegistry,
    maxIterations: 5,
  );

  // 执行任务
  print('任务: 计算 25 * 4 的结果');
  try {
    final result = await executor.execute({
      'input': '请计算 25 乘以 4 的结果',
    });
    print('结果: ${result['output']}');
  } catch (e) {
    print('执行出错: $e');
  }
}

/// 辅助函数：从记忆获取消息
Future<List<BaseMessage>> _getMemoryMessages(ConversationBufferMemory memory) async {
  final chatHistory = memory.chatHistory;
  if (chatHistory.isEmpty) {
    return [];
  }
  return chatHistory;
}

/// 内存文档加载器（用于示例）
class _MemoryDocumentLoader implements DocumentLoader {
  final List<Document> documents;

  _MemoryDocumentLoader(this.documents);

  @override
  Future<List<Document>> load() async => documents;

  @override
  Stream<Document> loadStream() async* {
    for (final doc in documents) {
      yield doc;
    }
  }
}
