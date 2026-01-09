# LangChain4d 示例

## 运行示例

### 前置要求

1. 安装 Dart SDK (>=3.0.0)
2. 确保 Ollama 服务正在运行（默认地址：http://127.0.0.1:11434）
3. 确保已拉取所需模型：
   - `qwen3-vl:8b`（聊天模型）
   - `nomic-embed-text:latest`（嵌入模型）

### 运行完整示例

```bash
cd examples
dart pub get
dart run complete_example.dart
```

### 配置说明

示例默认使用以下配置（可在 `complete_example.dart` 中修改）：

- **Ollama 服务器地址**: `http://127.0.0.1:11434`
- **聊天模型**: `qwen3-vl:8b`
- **嵌入模型**: `nomic-embed-text:latest`

## 示例说明

`complete_example.dart` 展示了 LangChain4d 的主要功能：

1. **基础聊天对话** - 简单的问答交互
2. **流式响应** - 实时流式输出
3. **文档处理和向量存储** - 文档加载、分割、嵌入和存储
4. **RAG（检索增强生成）** - 基于知识库的问答
5. **记忆管理** - 对话上下文记忆
6. **链式调用** - 组合多个处理步骤
7. **代理和工具** - 智能工具调用

## 自定义示例

你可以基于 `complete_example.dart` 创建自己的示例，或者单独运行某个功能模块。
