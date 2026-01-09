import 'dart:io';
import 'dart:convert';
import 'dart:math' as math;
import 'package:http/http.dart' as http;
import 'package:langchain4d_core/langchain4d_core.dart';

/// 计算器工具
class CalculatorTool implements Tool {
  @override
  String get name => 'calculator';

  @override
  String get description => 'Performs basic arithmetic operations. Input should be a mathematical expression like "2 + 2", "10 * 5", "(3 + 4) * 2", or "sqrt(16)". Supports +, -, *, /, ^, sqrt, sin, cos, tan, log, ln, abs, round, floor, ceil.';

  @override
  Map<String, dynamic>? get inputSchema => {
    'type': 'object',
    'properties': {
      'expression': {
        'type': 'string',
        'description': 'Mathematical expression to evaluate',
      },
    },
    'required': ['expression'],
  };

  @override
  Future<String> execute(String input) async {
    try {
      final result = _evaluateExpression(input.trim());
      return result.toString();
    } catch (e) {
      return 'Error: $e';
    }
  }

  double _evaluateExpression(String expression) {
    // 移除所有空格
    expression = expression.replaceAll(' ', '');
    
    // 处理括号
    while (expression.contains('(')) {
      final start = expression.lastIndexOf('(');
      final end = expression.indexOf(')', start);
      if (end == -1) throw FormatException('Unmatched parenthesis');
      
      final inner = expression.substring(start + 1, end);
      final innerResult = _evaluateExpression(inner);
      expression = expression.substring(0, start) + 
                   innerResult.toString() + 
                   expression.substring(end + 1);
    }
    
    // 处理函数
    expression = _processFunctions(expression);
    
    // 处理幂运算
    expression = _processOperators(expression, ['^'], (a, b, op) => math.pow(a, b).toDouble());
    
    // 处理乘除
    expression = _processOperators(expression, ['*', '/'], (a, b, op) {
      return op == '*' ? a * b : a / b;
    });
    
    // 处理加减
    expression = _processOperators(expression, ['+', '-'], (a, b, op) {
      return op == '+' ? a + b : a - b;
    });
    
    return double.parse(expression);
  }

  String _processFunctions(String expression) {
    final functions = {
      'sqrt': (double x) => math.sqrt(x),
      'sin': (double x) => math.sin(x),
      'cos': (double x) => math.cos(x),
      'tan': (double x) => math.tan(x),
      'log': (double x) => math.log(x) / math.ln10,
      'ln': (double x) => math.log(x),
      'abs': (double x) => x.abs(),
      'round': (double x) => x.round().toDouble(),
      'floor': (double x) => x.floor().toDouble(),
      'ceil': (double x) => x.ceil().toDouble(),
    };
    
    for (final entry in functions.entries) {
      final funcName = entry.key;
      final func = entry.value;
      final regex = RegExp('$funcName\\(([^)]+)\\)');
      
      while (regex.hasMatch(expression)) {
        final match = regex.firstMatch(expression)!;
        final arg = double.parse(match.group(1)!);
        final result = func(arg);
        expression = expression.replaceFirst(
          match.group(0)!,
          result.toString(),
        );
      }
    }
    
    return expression;
  }

  String _processOperators(
    String expression,
    List<String> operators,
    double Function(double, double, String) operation,
  ) {
    // 处理负数（将运算符后的负号标记为 'n'）
    expression = expression.replaceAllMapped(
      RegExp(r'([+\-*/^])-'),
      (match) => '${match.group(1)}n',
    );
    
    for (final op in operators) {
      // 转义特殊字符用于正则表达式
      final escapedOp = op.replaceAll(RegExp(r'[.*+?^${}()|[\]\\]'), r'\$&');
      final regex = RegExp('([+-]?\\d+\\.?\\d*)\\s*$escapedOp\\s*([+-]?\\d+\\.?\\d*)');
      
      while (regex.hasMatch(expression)) {
        final match = regex.firstMatch(expression)!;
        final leftStr = match.group(1)!.replaceAll('n', '-');
        final rightStr = match.group(2)!.replaceAll('n', '-');
        final left = double.parse(leftStr);
        final right = double.parse(rightStr);
        final result = operation(left, right, op);
        
        // 格式化结果，避免科学计数法
        final resultStr = result.toStringAsFixed(10).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
        expression = expression.replaceFirst(
          match.group(0)!,
          resultStr,
        );
      }
    }
    
    // 恢复负数标记
    expression = expression.replaceAll('n', '-');
    
    return expression;
  }
}

/// 搜索工具（使用 DuckDuckGo 搜索 API）
class SearchTool implements Tool {
  /// HTTP 客户端
  final http.Client? client;

  /// 创建搜索工具
  SearchTool({http.Client? client}) : client = client ?? http.Client();

  @override
  String get name => 'search';

  @override
  String get description => 'Searches the web for information using DuckDuckGo. Input should be a search query string.';

  @override
  Map<String, dynamic>? get inputSchema => {
    'type': 'object',
    'properties': {
      'query': {
        'type': 'string',
        'description': 'Search query string',
      },
    },
    'required': ['query'],
  };

  @override
  Future<String> execute(String input) async {
    try {
      // 使用 DuckDuckGo Instant Answer API
      final uri = Uri.https(
        'api.duckduckgo.com',
        '/',
        {
          'q': input,
          'format': 'json',
          'no_html': '1',
          'skip_disambig': '1',
        },
      );

      final response = await (client ?? http.Client())
          .get(uri)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final results = <String>[];
        
        // 提取摘要
        final abstract = data['AbstractText'] as String?;
        if (abstract != null && abstract.isNotEmpty) {
          results.add('Abstract: $abstract');
        }
        
        // 提取答案
        final answer = data['Answer'] as String?;
        if (answer != null && answer.isNotEmpty) {
          results.add('Answer: $answer');
        }
        
        // 提取定义
        final definition = data['Definition'] as String?;
        if (definition != null && definition.isNotEmpty) {
          final source = data['DefinitionSource'] as String?;
          results.add('Definition: $definition${source != null ? " (Source: $source)" : ""}');
        }
        
        // 提取相关主题（最多3个）
        final relatedTopics = data['RelatedTopics'] as List?;
        if (relatedTopics != null && relatedTopics.isNotEmpty) {
          final topics = relatedTopics.take(3).map((topic) {
            if (topic is Map<String, dynamic>) {
              return topic['Text'] as String?;
            }
            return null;
          }).whereType<String>().toList();
          
          if (topics.isNotEmpty) {
            results.add('Related Topics:\n${topics.join('\n')}');
          }
        }
        
        if (results.isNotEmpty) {
          return results.join('\n\n');
        }
      }
      
      return 'No search results found for: $input';
    } catch (e) {
      return 'Search error: $e';
    }
  }
}

/// 代码执行工具（支持 Dart 代码执行）
class CodeExecutionTool implements Tool {
  /// 超时时间（秒）
  final int timeoutSeconds;

  /// 允许的命令白名单
  final List<String> allowedCommands;

  /// 创建代码执行工具
  CodeExecutionTool({
    this.timeoutSeconds = 10,
    List<String>? allowedCommands,
  }) : allowedCommands = allowedCommands ?? ['dart'];

  @override
  String get name => 'code_execution';

  @override
  String get description => 'Executes Dart code in a sandboxed environment. Input should be valid Dart code. Note: This is a basic implementation and should be used with caution in production.';

  @override
  Map<String, dynamic>? get inputSchema => {
    'type': 'object',
    'properties': {
      'code': {
        'type': 'string',
        'description': 'Dart code to execute',
      },
    },
    'required': ['code'],
  };

  @override
  Future<String> execute(String input) async {
    try {
      // 安全检查：不允许文件系统操作、网络请求等危险操作
      if (_containsDangerousCode(input)) {
        return 'Error: Code contains potentially dangerous operations and cannot be executed.';
      }

      // 创建临时文件
      final tempDir = Directory.systemTemp.createTempSync('code_exec_');
      final tempFile = File('${tempDir.path}/code.dart');
      
      try {
        // 包装代码以捕获输出
        final wrappedCode = '''
import 'dart:io';

void main() {
  try {
    $input
  } catch (e, stackTrace) {
    print('Error: \$e');
    print('StackTrace: \$stackTrace');
  }
}
''';

        await tempFile.writeAsString(wrappedCode);

        // 执行代码
        final process = await Process.start(
          'dart',
          ['run', tempFile.path],
          runInShell: true,
        );

        final output = await process.stdout
            .transform(const SystemEncoding().decoder)
            .join()
            .timeout(Duration(seconds: timeoutSeconds));

        final errorOutput = await process.stderr
            .transform(const SystemEncoding().decoder)
            .join()
            .timeout(Duration(seconds: timeoutSeconds));

        final exitCode = await process.exitCode.timeout(
          Duration(seconds: timeoutSeconds),
        );

        if (exitCode != 0) {
          return 'Execution failed with exit code $exitCode. Error: $errorOutput';
        }

        return output.isNotEmpty ? output : 'Code executed successfully (no output)';
      } finally {
        // 清理临时文件
        try {
          await tempDir.delete(recursive: true);
        } catch (_) {
          // 忽略清理错误
        }
      }
    } catch (e) {
      return 'Execution error: $e';
    }
  }

  /// 检查代码是否包含危险操作
  bool _containsDangerousCode(String code) {
    final dangerousPatterns = [
      'import \'dart:io\';',
      'import "dart:io";',
      'File(',
      'Directory(',
      'Process.',
      'Process.run',
      'Process.start',
      'HttpClient',
      'Socket',
      'ServerSocket',
      'Platform.',
      'exit(',
      'import \'package:',
    ];

    final lowerCode = code.toLowerCase();
    for (final pattern in dangerousPatterns) {
      if (lowerCode.contains(pattern.toLowerCase())) {
        return true;
      }
    }
    return false;
  }
}
