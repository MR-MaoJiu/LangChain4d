/// 工具抽象接口
abstract class Tool {
  /// 工具名称
  String get name;

  /// 工具描述
  String get description;

  /// 执行工具
  Future<String> execute(String input);

  /// 工具输入模式（用于验证）
  Map<String, dynamic>? get inputSchema => null;
}
