import 'dart:async';
import 'dart:math' as math;

/// 重试策略
class RetryPolicy {
  /// 最大重试次数
  final int maxRetries;

  /// 初始延迟（毫秒）
  final int initialDelayMs;

  /// 最大延迟（毫秒）
  final int maxDelayMs;

  /// 退避倍数
  final double backoffMultiplier;

  /// 可重试的异常类型
  final bool Function(Object error)? shouldRetry;

  /// 创建重试策略
  RetryPolicy({
    this.maxRetries = 3,
    this.initialDelayMs = 1000,
    this.maxDelayMs = 10000,
    this.backoffMultiplier = 2.0,
    this.shouldRetry,
  });

  /// 执行带重试的操作
  Future<T> execute<T>(Future<T> Function() operation) async {
    int attempt = 0;
    Object? lastError;

    while (attempt <= maxRetries) {
      try {
        return await operation();
      } catch (e) {
        lastError = e;
        if (attempt == maxRetries) {
          break;
        }
        if (shouldRetry != null && !shouldRetry!(e)) {
          break;
        }

        final delay = _calculateDelay(attempt);
        await Future.delayed(Duration(milliseconds: delay));
        attempt++;
      }
    }

    throw lastError ?? Exception('Unknown error');
  }

  /// 计算延迟时间（指数退避）
  int _calculateDelay(int attempt) {
    final delay = (initialDelayMs * math.pow(backoffMultiplier, attempt)).round();
    return math.min(delay, maxDelayMs);
  }
}

/// 错误处理器
class ErrorHandler {
  /// 处理错误
  static void handleError(Object error, StackTrace stackTrace) {
    // 记录错误
    print('Error: $error');
    print('StackTrace: $stackTrace');
    // 这里可以添加更多的错误处理逻辑，如发送到日志服务等
  }
}

/// 熔断器
class CircuitBreaker {
  /// 失败阈值
  final int failureThreshold;

  /// 超时时间（毫秒）
  final int timeoutMs;

  /// 半开状态超时（毫秒）
  final int halfOpenTimeoutMs;

  /// 失败计数
  int _failureCount = 0;

  /// 最后失败时间
  DateTime? _lastFailureTime;

  /// 状态
  CircuitState _state = CircuitState.closed;

  /// 创建熔断器
  CircuitBreaker({
    this.failureThreshold = 5,
    this.timeoutMs = 60000,
    this.halfOpenTimeoutMs = 30000,
  });

  /// 执行操作
  Future<T> execute<T>(Future<T> Function() operation) async {
    if (_state == CircuitState.open) {
      if (_shouldAttemptReset()) {
        _state = CircuitState.halfOpen;
      } else {
        throw StateError('Circuit breaker is open');
      }
    }

    try {
      final result = await operation().timeout(
        Duration(milliseconds: timeoutMs),
      );
      _onSuccess();
      return result;
    } catch (e) {
      _onFailure();
      rethrow;
    }
  }

  /// 检查是否应该尝试重置
  bool _shouldAttemptReset() {
    if (_lastFailureTime == null) return true;
    final elapsed = DateTime.now().difference(_lastFailureTime!);
    return elapsed.inMilliseconds >= halfOpenTimeoutMs;
  }

  /// 成功回调
  void _onSuccess() {
    _failureCount = 0;
    _state = CircuitState.closed;
  }

  /// 失败回调
  void _onFailure() {
    _failureCount++;
    _lastFailureTime = DateTime.now();

    if (_failureCount >= failureThreshold) {
      _state = CircuitState.open;
    } else if (_state == CircuitState.halfOpen) {
      _state = CircuitState.open;
    }
  }
}

/// 熔断器状态
enum CircuitState {
  closed, // 正常状态
  open, // 打开状态（拒绝请求）
  halfOpen, // 半开状态（尝试恢复）
}
