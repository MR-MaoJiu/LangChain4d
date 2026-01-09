import 'package:langchain4d_core/langchain4d_core.dart';
import '../chains/llm_chain.dart';
import '../prompts/prompt_template_impl.dart';

/// ReAct 代理
class ReActAgent implements Agent {
  /// LLM 链
  final LLMChain llmChain;

  /// 工具列表
  @override
  final List<Tool> tools;

  /// 代理名称
  @override
  final String name = 'react_agent';

  /// 创建 ReAct 代理
  ReActAgent({
    required ChatModel llm,
    required this.tools,
  }) : llmChain = LLMChain(
          llm: llm,
          prompt: PromptTemplateImpl(
            template: _reactPromptTemplate,
            inputVariables: ['input', 'agent_scratchpad', 'tool_names', 'tool_descriptions'],
          ),
        );

  @override
  Future<AgentOutput> execute(AgentInput input) async {
    final steps = <AgentStep>[];
    String agentScratchpad = '';

    for (int i = 0; i < 10; i++) {
      final result = await llmChain.invoke({
        'input': input['input'] as String,
        'agent_scratchpad': agentScratchpad,
        'tool_names': tools.map((t) => t.name).join(', '),
        'tool_descriptions': tools.map((t) => '${t.name}: ${t.description}').join('\n'),
      });

      final response = result['text'] as String;
      
      // 解析响应
      final parsed = _parseResponse(response);
      
      if (parsed['finalAnswer'] != null) {
        // 找到最终答案
        return {
          'output': parsed['finalAnswer'] as String,
          'intermediate_steps': steps,
        };
      }
      
      if (parsed['action'] != null && parsed['actionInput'] != null) {
        // 执行工具
        final action = parsed['action'] as String;
        final actionInput = parsed['actionInput'] as String;
        
        final tool = tools.firstWhere(
          (t) => t.name == action,
          orElse: () => throw ArgumentError('Tool not found: $action'),
        );
        
        final observation = await tool.execute(actionInput);
        
        final step = AgentStep(
          action: AgentAction(
            tool: action,
            toolInput: actionInput,
            log: response,
          ),
          observation: observation,
        );
        
        steps.add(step);
        agentScratchpad += '\n$response\nObservation: $observation';
      } else {
        // 无法解析，添加思考到 scratchpad
        agentScratchpad += '\n$response';
      }
    }

    return {
      'output': 'Max iterations reached',
      'intermediate_steps': steps,
    };
  }

  @override
  Future<AgentStep> plan(
    List<AgentStep> intermediateSteps,
    AgentInput input,
  ) async {
    // 构建 agent scratchpad
    String agentScratchpad = '';
    for (final step in intermediateSteps) {
      if (step.action != null) {
        agentScratchpad += '\n${step.action!.log}';
      }
      if (step.observation != null) {
        agentScratchpad += '\nObservation: ${step.observation}';
      }
    }

    final result = await llmChain.invoke({
      'input': input['input'] as String,
      'agent_scratchpad': agentScratchpad,
      'tool_names': tools.map((t) => t.name).join(', '),
      'tool_descriptions': tools.map((t) => '${t.name}: ${t.description}').join('\n'),
    });

    final response = result['text'] as String;
    final parsed = _parseResponse(response);

    if (parsed['finalAnswer'] != null) {
      return AgentStep(observation: parsed['finalAnswer'] as String);
    }

    if (parsed['action'] != null && parsed['actionInput'] != null) {
      return AgentStep(
        action: AgentAction(
          tool: parsed['action'] as String,
          toolInput: parsed['actionInput'] as String,
          log: response,
        ),
      );
    }

    return AgentStep(observation: response);
  }

  /// 解析 LLM 响应，提取 Thought, Action, Action Input, Final Answer
  Map<String, dynamic> _parseResponse(String response) {
    final result = <String, dynamic>{};

    // 提取 Final Answer
    final finalAnswerMatch = RegExp(
      r'Final\s+Answer\s*:?\s*(.+)',
      caseSensitive: false,
      dotAll: true,
    ).firstMatch(response);
    if (finalAnswerMatch != null) {
      result['finalAnswer'] = finalAnswerMatch.group(1)?.trim();
      return result;
    }

    // 提取 Action
    final actionMatch = RegExp(
      r'Action\s*:?\s*([^\n]+)',
      caseSensitive: false,
    ).firstMatch(response);
    if (actionMatch != null) {
      result['action'] = actionMatch.group(1)?.trim();
    }

    // 提取 Action Input
    final actionInputMatch = RegExp(
      r'Action\s+Input\s*:?\s*(.+?)(?=\n(?:Thought|Action|Final|$))',
      caseSensitive: false,
      dotAll: true,
    ).firstMatch(response);
    if (actionInputMatch != null) {
      result['actionInput'] = actionInputMatch.group(1)?.trim();
    }

    return result;
  }

  static const String _reactPromptTemplate = '''
You are a helpful assistant. Use the following tools to answer the question.

Available tools:
{tool_descriptions}

Question: {input}

{agent_scratchpad}

Think step by step. Use the format:
Thought: [your thought]
Action: [tool name]
Action Input: [input to tool]
Observation: [result from tool]
... (repeat as needed)
Final Answer: [your final answer]
''';
}
