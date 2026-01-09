import '../tools/tool.dart';

/// 代理输入
typedef AgentInput = Map<String, dynamic>;

/// 代理输出
typedef AgentOutput = Map<String, dynamic>;

/// 代理步骤
class AgentStep {
  /// 动作
  final AgentAction? action;

  /// 观察结果
  final String? observation;

  const AgentStep({
    this.action,
    this.observation,
  });

  @override
  String toString() => 'AgentStep(action: $action, observation: $observation)';
}

/// 代理动作
class AgentAction {
  /// 工具名称
  final String tool;

  /// 工具输入
  final String toolInput;

  /// 日志
  final String log;

  const AgentAction({
    required this.tool,
    required this.toolInput,
    required this.log,
  });

  @override
  String toString() => 'AgentAction(tool: $tool, input: $toolInput)';
}

/// 代理完成
class AgentFinish {
  /// 返回值
  final Map<String, dynamic> returnValues;

  /// 日志
  final String log;

  const AgentFinish({
    required this.returnValues,
    required this.log,
  });

  @override
  String toString() => 'AgentFinish(returnValues: $returnValues)';
}

/// 代理抽象接口
abstract class Agent {
  /// 代理名称
  String get name;

  /// 可用工具列表
  List<Tool> get tools;

  /// 执行代理
  Future<AgentOutput> execute(AgentInput input);

  /// 规划步骤
  Future<AgentStep> plan(List<AgentStep> intermediateSteps, AgentInput input);
}
