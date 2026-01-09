import 'package:langchain4d_core/langchain4d_core.dart';

/// 工具注册表
class ToolRegistry {
  /// 工具映射
  final Map<String, Tool> _tools = {};

  /// 注册工具
  void register(Tool tool) {
    _tools[tool.name] = tool;
  }

  /// 获取工具
  Tool? getTool(String name) {
    return _tools[name];
  }

  /// 获取所有工具
  List<Tool> getAllTools() {
    return _tools.values.toList();
  }

  /// 移除工具
  void unregister(String name) {
    _tools.remove(name);
  }

  /// 清空所有工具
  void clear() {
    _tools.clear();
  }
}
