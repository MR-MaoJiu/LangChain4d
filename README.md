# LangChain4d

LangChain4d 是 LangChain 的 Dart 语言实现，提供完整的 LLM 应用开发框架。

## 特性

- 🚀 **统一 API**: 支持多种 LLM 提供商和向量数据库
- 🔗 **链式调用**: 灵活组合多个组件
- 🤖 **代理系统**: 智能工具调用和任务执行
- 📚 **RAG 支持**: 完整的检索增强生成流程
- 🏢 **企业级**: 监控、日志、安全等企业功能
- 📱 **跨平台**: 支持 Dart VM 和 Flutter

## 安装

```yaml
dependencies:
  langchain4d: ^0.1.0
  langchain4d_openai: ^0.1.0
```

## 快速开始

### 运行完整示例（使用 Ollama）

```bash
# 运行示例（使用 Ollama）
cd examples
dart pub get
dart run complete_example.dart
```

示例默认使用 Ollama 服务器（http://127.0.0.1:11434）和以下模型：
- 聊天模型：`qwen3-vl:8b`
- 嵌入模型：`nomic-embed-text:latest`

完整示例展示了以下功能：
- 基础聊天对话
- 流式响应
- 文档处理和向量存储
- RAG（检索增强生成）
- 记忆管理
- 链式调用
- 代理和工具使用

### 基础使用（Ollama）

```dart
import 'package:langchain4d/langchain4d.dart';
import 'package:langchain4d_ollama/langchain4d_ollama.dart';

void main() async {
  final chatModel = OllamaChatModel(
    baseUrl: 'http://127.0.0.1:11434',
    modelName: 'qwen3-vl:8b',
  );
  final response = await chatModel.generate([
    HumanMessage(content: 'Hello, world!')
  ]);
  print(response.content);
}
```

### 使用 OpenAI（可选）

```dart
import 'package:langchain4d/langchain4d.dart';
import 'package:langchain4d_openai/langchain4d_openai.dart';

void main() async {
  final chatModel = OpenAIChatModel(apiKey: 'your-api-key');
  final response = await chatModel.generate([
    HumanMessage(content: 'Hello, world!')
  ]);
  print(response.content);
}
```

## 项目结构

- `langchain4d_core/` - 核心抽象层
- `langchain4d/` - 主模块
- `langchain4d_openai/` - OpenAI 集成
- `langchain4d_anthropic/` - Anthropic 集成
- `langchain4d_google/` - Google 集成
- `langchain4d_ollama/` - Ollama 集成
- `langchain4d_pinecone/` - Pinecone 向量存储
- `langchain4d_chroma/` - Chroma 向量存储
- `langchain4d_weaviate/` - Weaviate 向量存储
- `langchain4d_local/` - 本地向量存储
- `langchain4d_enterprise/` - 企业级功能

## 文档

详细文档请参考 [文档目录](docs/)。

### 文档导航

- 📚 [快速开始](docs/getting_started.md) - 安装、配置和第一个程序
- 🏗️ [架构设计](docs/architecture.md) - 深入了解框架架构
- 💡 [核心概念](docs/core_concepts.md) - 详细的核心概念说明
- 📖 [API 参考](docs/api_reference.md) - 完整的 API 文档
- 🎯 [最佳实践](docs/best_practices.md) - 使用建议和技巧
- 💻 [示例集合](docs/examples.md) - 各种使用场景的示例代码

## 许可证

MIT License
