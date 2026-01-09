import 'package:langchain4d_core/langchain4d_core.dart';

/// 顺序链
class SequentialChain implements Chain {
  /// 链列表
  final List<Chain> chains;

  /// 链名称
  @override
  final String name = 'sequential_chain';

  /// 输入键（第一个链的输入键）
  @override
  List<String> get inputKeys => chains.first.inputKeys;

  /// 输出键（最后一个链的输出键）
  @override
  List<String> get outputKeys => chains.last.outputKeys;

  /// 创建顺序链
  SequentialChain({required this.chains}) {
    if (chains.isEmpty) {
      throw ArgumentError('Chains list cannot be empty');
    }
  }

  @override
  Future<ChainOutput> invoke(ChainInput input) async {
    ChainOutput currentOutput = input;
    for (final chain in chains) {
      currentOutput = await chain.invoke(currentOutput);
    }
    return currentOutput;
  }

  @override
  Stream<ChainOutput> stream(ChainInput input) async* {
    ChainOutput currentOutput = input;
    for (int i = 0; i < chains.length; i++) {
      if (i == chains.length - 1) {
        // 最后一个链使用流式
        yield* chains[i].stream(currentOutput);
      } else {
        currentOutput = await chains[i].invoke(currentOutput);
      }
    }
  }

  @override
  Future<List<ChainOutput>> batch(List<ChainInput> inputs) async {
    final results = <ChainOutput>[];
    for (final input in inputs) {
      results.add(await invoke(input));
    }
    return results;
  }
}
