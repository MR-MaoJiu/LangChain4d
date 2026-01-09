/// 指标收集器
class MetricsCollector {
  /// 请求计数
  int _requestCount = 0;

  /// 错误计数
  int _errorCount = 0;

  /// Token 使用量
  int _totalTokens = 0;

  /// 延迟列表
  final List<int> _latencies = [];

  /// 记录请求
  void recordRequest({int? tokens, int? latencyMs}) {
    _requestCount++;
    if (tokens != null) {
      _totalTokens += tokens;
    }
    if (latencyMs != null) {
      _latencies.add(latencyMs);
    }
  }

  /// 记录错误
  void recordError() {
    _errorCount++;
  }

  /// 获取指标
  Map<String, dynamic> getMetrics() {
    final avgLatency = _latencies.isEmpty
        ? 0
        : _latencies.reduce((a, b) => a + b) / _latencies.length;

    return {
      'request_count': _requestCount,
      'error_count': _errorCount,
      'error_rate': _requestCount > 0 ? _errorCount / _requestCount : 0.0,
      'total_tokens': _totalTokens,
      'average_latency_ms': avgLatency.round(),
    };
  }

  /// 重置指标
  void reset() {
    _requestCount = 0;
    _errorCount = 0;
    _totalTokens = 0;
    _latencies.clear();
  }
}
