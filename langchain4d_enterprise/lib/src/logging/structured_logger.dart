import 'dart:convert';
import 'package:logging/logging.dart';

/// 结构化日志记录器
class StructuredLogger {
  final Logger _logger;

  /// 创建结构化日志记录器
  StructuredLogger(String name) : _logger = Logger(name);

  /// 记录信息
  void info(String message, {Map<String, dynamic>? context}) {
    _log(Level.INFO, message, context);
  }

  /// 记录警告
  void warning(String message, {Map<String, dynamic>? context}) {
    _log(Level.WARNING, message, context);
  }

  /// 记录错误
  void error(String message, {Map<String, dynamic>? context, Object? error, StackTrace? stackTrace}) {
    final contextWithError = {
      ...?context,
      if (error != null) 'error': error.toString(),
      if (stackTrace != null) 'stackTrace': stackTrace.toString(),
    };
    _log(Level.SEVERE, message, contextWithError);
  }

  /// 记录调试信息
  void debug(String message, {Map<String, dynamic>? context}) {
    _log(Level.FINE, message, context);
  }

  /// 内部日志方法
  void _log(Level level, String message, Map<String, dynamic>? context) {
    final logData = {
      'message': message,
      'timestamp': DateTime.now().toIso8601String(),
      if (context != null) ...context,
    };
    _logger.log(level, jsonEncode(logData));
  }
}
