import 'package:langchain4d_core/langchain4d_core.dart';
import '../tools/tool_registry.dart';

/// 代理执行器
class AgentExecutor {
  /// 代理
  final Agent agent;

  /// 工具注册表
  final ToolRegistry toolRegistry;

  /// 最大迭代次数
  final int maxIterations;

  /// 创建代理执行器
  AgentExecutor({
    required this.agent,
    required this.toolRegistry,
    this.maxIterations = 10,
  });

  /// 执行代理
  Future<AgentOutput> execute(AgentInput input) async {
    int iterations = 0;
    final intermediateSteps = <AgentStep>[];

    while (iterations < maxIterations) {
      iterations++;

      final step = await agent.plan(intermediateSteps, input);

      if (step.action != null) {
        // 执行工具
        final tool = toolRegistry.getTool(step.action!.tool);
        if (tool == null) {
          throw ArgumentError('Tool not found: ${step.action!.tool}');
        }

        final observation = await tool.execute(step.action!.toolInput);
        intermediateSteps.add(AgentStep(
          action: step.action,
          observation: observation,
        ));
      } else if (step.observation != null) {
        // 完成
        return {
          'output': step.observation!,
          'intermediate_steps': intermediateSteps,
        };
      }
    }

    throw StateError('Max iterations reached');
  }
}
