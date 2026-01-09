import 'dart:async';

/// 速率限制器（Token Bucket 算法）
class RateLimiter {
  /// 容量（token 数量）
  final int capacity;

  /// 填充速率（每秒填充的 token 数）
  final double refillRate;

  /// 当前 token 数量
  double _tokens;

  /// 最后更新时间
  DateTime _lastUpdate;

  /// 创建速率限制器
  RateLimiter({
    required this.capacity,
    required this.refillRate,
  })  : _tokens = capacity.toDouble(),
        _lastUpdate = DateTime.now();

  /// 尝试获取 token
  bool tryAcquire({int tokens = 1}) {
    _refill();
    if (_tokens >= tokens) {
      _tokens -= tokens;
      return true;
    }
    return false;
  }

  /// 获取 token（阻塞直到可用）
  Future<void> acquire({int tokens = 1}) async {
    while (!tryAcquire(tokens: tokens)) {
      final waitTime = ((tokens - _tokens) / refillRate * 1000).ceil();
      await Future.delayed(Duration(milliseconds: waitTime));
    }
  }

  /// 填充 token
  void _refill() {
    final now = DateTime.now();
    final elapsed = now.difference(_lastUpdate).inSeconds.toDouble();
    _tokens = (_tokens + elapsed * refillRate).clamp(0.0, capacity.toDouble());
    _lastUpdate = now;
  }
}

/// 滑动窗口速率限制器
class SlidingWindowRateLimiter {
  /// 时间窗口（秒）
  final int windowSeconds;

  /// 最大请求数
  final int maxRequests;

  /// 请求时间戳列表
  final List<DateTime> _requests = [];

  /// 创建滑动窗口速率限制器
  SlidingWindowRateLimiter({
    required this.windowSeconds,
    required this.maxRequests,
  });

  /// 尝试获取许可
  bool tryAcquire() {
    final now = DateTime.now();
    _cleanOldRequests(now);

    if (_requests.length < maxRequests) {
      _requests.add(now);
      return true;
    }
    return false;
  }

  /// 清理过期请求
  void _cleanOldRequests(DateTime now) {
    final cutoff = now.subtract(Duration(seconds: windowSeconds));
    _requests.removeWhere((time) => time.isBefore(cutoff));
  }
}
