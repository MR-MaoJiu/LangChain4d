import 'package:langchain4d_core/langchain4d_core.dart';

/// 提示模板实现
class PromptTemplateImpl implements PromptTemplate {
  /// 模板字符串
  @override
  final String template;

  /// 输入变量列表
  @override
  final List<String> inputVariables;

  /// 创建提示模板
  PromptTemplateImpl({
    required this.template,
    List<String>? inputVariables,
  }) : inputVariables = inputVariables ?? _extractVariables(template);

  /// 从模板字符串提取变量
  static List<String> _extractVariables(String template) {
    final variables = <String>[];
    final regex = RegExp(r'\{\{(\w+)\}\}');
    final matches = regex.allMatches(template);
    for (final match in matches) {
      final variable = match.group(1);
      if (variable != null && !variables.contains(variable)) {
        variables.add(variable);
      }
    }
    return variables;
  }

  @override
  String format(Map<String, dynamic> values) {
    String result = template;
    for (final variable in inputVariables) {
      final value = values[variable];
      if (value == null) {
        throw ArgumentError('Missing value for variable: $variable');
      }
      result = result.replaceAll('{{$variable}}', value.toString());
    }
    return result;
  }

  @override
  PromptTemplate partial(Map<String, dynamic> values) {
    final newTemplate = format(values);
    final remainingVariables = inputVariables
        .where((v) => !values.containsKey(v))
        .toList();
    return PromptTemplateImpl(
      template: newTemplate,
      inputVariables: remainingVariables,
    );
  }
}
