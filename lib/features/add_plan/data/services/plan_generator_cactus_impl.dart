import 'package:goal_master/features/add_plan/domain/services/plan_generator_service.dart';
import 'package:ai_features/ai_llm/domain/datasources/llm_datasource.dart';

class PlanGeneratorCactusImpl implements PlanGeneratorService {
  final LlmDatasource _llmDatasource;

  PlanGeneratorCactusImpl(this._llmDatasource);

  @override
  Future<String> generatePlanJson(Map<String, dynamic> input) async {
    // Временно фиксированные значения
    input['age'] = 21;
    input['week'] = 1;
    input['completed_tasks'] = [];
    input['previous_week_average_complexity'] = 0;

    final prompt = '''
goal: ${input['goal']}
age: ${input['age']}
budget: ${input['budget']}
background: ${input['experience'] ?? 'No background'}
week: ${input['week']}
availability: ${input['availability']}
completed_tasks: ${input['completed_tasks']}
previous_week_average_complexity: ${input['previous_week_average_complexity']}
''';

    if (!_llmDatasource.isInitialized()) {
      await _llmDatasource.init();
    }

    final generatedText = await _llmDatasource.generateText(prompt);


    print('Generated text from LLM: $generatedText');
    return generatedText;
  }
}