/// 链输入
typedef ChainInput = Map<String, dynamic>;

/// 链输出
typedef ChainOutput = Map<String, dynamic>;

/// 链抽象接口
abstract class Chain {
  /// 链名称
  String get name;

  /// 输入键列表
  List<String> get inputKeys;

  /// 输出键列表
  List<String> get outputKeys;

  /// 执行链
  Future<ChainOutput> invoke(ChainInput input);

  /// 流式执行链
  Stream<ChainOutput> stream(ChainInput input);

  /// 批量执行链
  Future<List<ChainOutput>> batch(List<ChainInput> inputs);
}
