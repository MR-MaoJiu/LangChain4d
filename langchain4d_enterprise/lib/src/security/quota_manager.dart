/// 配额管理器
class QuotaManager {
  /// 用户配额映射
  final Map<String, UserQuota> _quotas = {};

  /// 检查配额
  bool checkQuota(String userId, {int tokens = 1}) {
    final quota = _quotas[userId];
    if (quota == null) {
      return true; // 没有配额限制
    }
    return quota.remaining >= tokens;
  }

  /// 使用配额
  void useQuota(String userId, {int tokens = 1}) {
    final quota = _quotas[userId];
    if (quota != null) {
      quota.remaining -= tokens;
    }
  }

  /// 设置配额
  void setQuota(String userId, int total) {
    _quotas[userId] = UserQuota(total: total, remaining: total);
  }

  /// 重置配额
  void resetQuota(String userId) {
    final quota = _quotas[userId];
    if (quota != null) {
      quota.remaining = quota.total;
    }
  }
}

/// 用户配额
class UserQuota {
  /// 总配额
  final int total;

  /// 剩余配额
  int remaining;

  UserQuota({
    required this.total,
    required this.remaining,
  });
}
