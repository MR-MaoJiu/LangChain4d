/// 提示模板抽象接口
abstract class PromptTemplate {
  /// 模板字符串
  String get template;

  /// 输入变量列表
  List<String> get inputVariables;

  /// 格式化提示
  String format(Map<String, dynamic> values);

  /// 部分格式化（返回新的模板）
  PromptTemplate partial(Map<String, dynamic> values);
}

/// 提示值类型
typedef PromptValue = String;
