import 'package:goal_master/features/add_plan/domain/services/plan_generator_service.dart';

class PlanGeneratorMockImpl implements PlanGeneratorService {
  @override
  Future<String> generatePlanJson(Map<String, dynamic> input) async {
    // Mock JSON: 3 задачи
    return '''
    {
      "roadmap": [
        {
          "Subgoal": "Mock Subgoal",
          "tasks": [
            {
              "title": "${input['goal']} Task 1",
              "description": "Description 1",
              "repeat": 1
            },
            {
              "title": "${input['goal']} Task 2",
              "description": "Description 2",
              "repeat": 3
            },
            {
              "title": "${input['goal']} Task 3",
              "description": "Description 3",
              "repeat": 2
            }
          ]
        }
      ]
    }''';
  }


}