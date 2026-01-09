import 'package:langchain4d_core/langchain4d_core.dart';
import '../prompts/prompt_template_impl.dart';

/// LLM 链
class LLMChain implements Chain {
  /// LLM 模型
  final ChatModel llm;

  /// 提示模板
  final PromptTemplate prompt;

  /// 输出键
  @override
  final String name = 'llm_chain';

  /// 输入键
  @override
  final List<String> inputKeys;

  /// 输出键
  @override
  final List<String> outputKeys;

  /// 创建 LLM 链
  LLMChain({
    required this.llm,
    required this.prompt,
    String outputKey = 'text',
  })  : inputKeys = prompt.inputVariables,
        outputKeys = [outputKey];

  @override
  Future<ChainOutput> invoke(ChainInput input) async {
    final formattedPrompt = prompt.format(input);
    final messages = [HumanMessage(content: formattedPrompt)];
    final response = await llm.generate(messages);
    return {outputKeys.first: response.content};
  }

  @override
  Stream<ChainOutput> stream(ChainInput input) async* {
    final formattedPrompt = prompt.format(input);
    final messages = [HumanMessage(content: formattedPrompt)];
    await for (final response in llm.stream(messages)) {
      yield {outputKeys.first: response.content};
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
