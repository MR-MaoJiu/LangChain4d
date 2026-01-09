import 'package:langchain4d_core/langchain4d_core.dart';
import '../document_loaders/document_loader.dart';
import '../splitters/text_splitter.dart';
import '../chains/retrieval_qa_chain.dart';

/// RAG 管道
class RAGPipeline {
  /// 文档加载器
  final DocumentLoader documentLoader;

  /// 文本分割器
  final TextSplitter textSplitter;

  /// 嵌入模型
  final EmbeddingModel embeddingModel;

  /// 向量存储
  final VectorStore vectorStore;

  /// LLM 模型
  final ChatModel llm;

  /// 创建 RAG 管道
  RAGPipeline({
    required this.documentLoader,
    required this.textSplitter,
    required this.embeddingModel,
    required this.vectorStore,
    required this.llm,
  });

  /// 加载和处理文档
  Future<void> loadDocuments() async {
    final documents = await documentLoader.load();
    final splitDocs = textSplitter.splitDocuments(documents);

    // 生成嵌入向量
    final texts = splitDocs.map((d) => d.content).toList();
    final embeddings = await embeddingModel.embedBatch(texts);

    // 存储到向量数据库
    await vectorStore.addDocuments(
      documents: splitDocs,
      embeddings: embeddings,
    );
  }

  /// 查询
  Future<String> query(String question) async {
    final retriever = VectorStoreRetriever(
      vectorStore: vectorStore,
      embeddingModel: embeddingModel,
    );

    final chain = RetrievalQAChain(
      llm: llm,
      retriever: retriever,
    );

    final result = await chain.invoke({'query': question});
    return result['result'] as String;
  }
}
