import '../message.dart';

/// 记忆变量
class MemoryVariables {
  /// 变量映射
  final Map<String, dynamic> variables;

  const MemoryVariables(this.variables);

  /// 获取消息列表
  List<BaseMessage>? get messages {
    final msgs = variables['messages'];
    if (msgs is List) {
      return msgs.cast<BaseMessage>();
    }
    return null;
  }

  /// 获取历史记录
  String? get history {
    return variables['history'] as String?;
  }

  @override
  String toString() => 'MemoryVariables($variables)';
}

/// 记忆管理抽象接口
abstract class Memory {
  /// 保存上下文
  Future<void> saveContext({
    required Map<String, dynamic> inputs,
    required Map<String, dynamic> outputs,
  });

  /// 加载记忆变量
  Future<MemoryVariables> loadMemoryVariables([Map<String, dynamic>? inputs]);

  /// 清空记忆
  Future<void> clear();
}
