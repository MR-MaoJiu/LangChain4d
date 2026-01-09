import 'package:langchain4d_core/langchain4d_core.dart';

/// 检索问答链
class RetrievalQAChain implements Chain {
  /// LLM 模型
  final ChatModel llm;

  /// 检索器
  final Retriever retriever;

  /// 提示模板
  final PromptTemplate? prompt;

  /// 链名称
  @override
  final String name = 'retrieval_qa_chain';

  /// 输入键
  @override
  final List<String> inputKeys = ['query'];

  /// 输出键
  @override
  final List<String> outputKeys = ['result'];

  /// 创建检索问答链
  RetrievalQAChain({
    required this.llm,
    required this.retriever,
    this.prompt,
  });

  @override
  Future<ChainOutput> invoke(ChainInput input) async {
    final query = input['query'] as String? ?? input['question'] as String?;
    if (query == null) {
      throw ArgumentError('Input must contain either "query" or "question" key');
    }

    final docs = await retriever.getRelevantDocuments(query);

    if (docs.isEmpty) {
      return {
        'result': 'I could not find any relevant information to answer your question.',
        'source_documents': <Map<String, dynamic>>[],
      };
    }

    final context = docs.map((d) => d.content).join('\n\n');
    
    // 构建提示
    final promptText = prompt?.format({
      'context': context,
      'question': query,
    }) ?? _defaultPromptTemplate(context, query);

    final messages = [HumanMessage(content: promptText)];
    final response = await llm.generate(messages);

    return {
      'result': response.content,
      'source_documents': docs.map((d) => d.toJson()).toList(),
    };
  }

  /// 默认提示模板
  String _defaultPromptTemplate(String context, String question) {
    return '''Use the following pieces of context to answer the question at the end. 
If you don't know the answer, just say that you don't know, don't try to make up an answer.

Context:
$context

Question: $question

Helpful Answer:''';
  }

  @override
  Stream<ChainOutput> stream(ChainInput input) async* {
    final result = await invoke(input);
    yield result;
  }

  @override
  Future<List<ChainOutput>> batch(List<ChainInput> inputs) async {
    final results = <ChainOutput>[];
    for (final input in inputs) {
      results.add(await invoke(input));
    }
    return results;
  }
}

/// 检索器接口
abstract class Retriever {
  Future<List<Document>> getRelevantDocuments(String query);
}

/// 向量存储检索器
class VectorStoreRetriever implements Retriever {
  final VectorStore vectorStore;
  final EmbeddingModel embeddingModel;
  final int k;

  VectorStoreRetriever({
    required this.vectorStore,
    required this.embeddingModel,
    this.k = 4,
  });

  @override
  Future<List<Document>> getRelevantDocuments(String query) async {
    final queryEmbedding = await embeddingModel.embed(query);
    final results = await vectorStore.similaritySearch(
      queryEmbedding: queryEmbedding,
      k: k,
    );
    return results.map((r) => r.document).toList();
  }
}
