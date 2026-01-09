/// LangChain 异常基类
class LangChainException implements Exception {
  /// 错误消息
  final String message;

  /// 原始异常（如果有）
  final Object? cause;

  const LangChainException(this.message, [this.cause]);

  @override
  String toString() {
    if (cause != null) {
      return 'LangChainException: $message\nCaused by: $cause';
    }
    return 'LangChainException: $message';
  }
}

/// 配置异常
class ConfigurationException extends LangChainException {
  const ConfigurationException(super.message, [super.cause]);
}

/// 验证异常
class ValidationException extends LangChainException {
  const ValidationException(super.message, [super.cause]);
}

/// API 异常
class APIException extends LangChainException {
  /// HTTP 状态码
  final int? statusCode;

  const APIException(super.message, [this.statusCode, super.cause]);

  @override
  String toString() {
    if (statusCode != null) {
      return 'APIException: $message (Status: $statusCode)';
    }
    return super.toString();
  }
}

/// 解析异常
class ParseException extends LangChainException {
  const ParseException(super.message, [super.cause]);
}
