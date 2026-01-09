/// LangChain4d 核心抽象层
library langchain4d_core;

// 基础数据结构
export 'src/document.dart';
export 'src/message.dart';
export 'src/embedding.dart';

// 核心接口
export 'src/models/chat_model.dart' hide Tool show FunctionTool, ChatModel, ChatResponse, TokenUsage;
export 'src/models/embedding_model.dart';
export 'src/stores/vector_store.dart';
export 'src/prompts/prompt_template.dart';
export 'src/memory/memory.dart';
export 'src/chains/chain.dart';
export 'src/agents/agent.dart';
export 'src/tools/tool.dart';
export 'src/callbacks/callback_handler.dart';

// 异常
export 'src/exceptions/langchain_exception.dart';
