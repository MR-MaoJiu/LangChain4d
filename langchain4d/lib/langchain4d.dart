/// LangChain4d 主模块
library langchain4d;

// 导出核心模块（包含 Document, Message 等基础类型）
export 'package:langchain4d_core/langchain4d_core.dart';

// 文档处理
export 'src/document_loaders/document_loader.dart';
export 'src/document_loaders/text_loader.dart';
export 'src/splitters/text_splitter.dart';
export 'src/splitters/recursive_character_text_splitter.dart';

// 提示模板
export 'src/prompts/prompt_template_impl.dart';
export 'src/prompts/chat_prompt_template.dart';

// 记忆管理
export 'src/memory/conversation_buffer_memory.dart';
export 'src/memory/conversation_summary_memory.dart';

// 链
export 'src/chains/llm_chain.dart';
export 'src/chains/sequential_chain.dart';
export 'src/chains/retrieval_qa_chain.dart' show RetrievalQAChain, Retriever, VectorStoreRetriever;

// RAG
export 'src/rag/rag_pipeline.dart';

// 工具
export 'src/tools/tool_registry.dart';
export 'src/tools/builtin_tools.dart';

// 代理
export 'src/agents/agent_executor.dart';
export 'src/agents/react_agent.dart';

// 回调
export 'src/callbacks/callback_manager.dart';
export 'src/callbacks/streaming_stdout_callback_handler.dart';

// 工具类
export 'src/utils/retry_policy.dart';
