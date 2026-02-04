import 'dart:convert';
import 'package:goal_master/app/di/di.dart';
import 'package:goal_master/core/data/services/unified_events_aggregator.dart';
import 'package:goal_master/core/domain/entities/todo_task.dart';
import 'package:goal_master/core/domain/repositories/todo_task_repository.dart';
import 'package:goal_master/core/domain/services/schedule_algorithm.dart';
import 'package:goal_master/features/add_plan/domain/entities/plan.dart';
import 'package:goal_master/features/add_plan/domain/repositories/plan_repository.dart';
import 'package:goal_master/features/add_plan/domain/services/plan_generator_service.dart';
import 'package:goal_master/features/calendar/presentation/calendar_notifier.dart';
import 'package:uuid/uuid.dart';

class CreatePlanUseCase {
  final PlanGeneratorService generatorService;
  final ScheduleAlgorithm scheduleAlgorithm;
  final PlanRepository planRepository;
  final TodoTaskRepository taskRepository;
  final UnifiedEventAggregator unifiedEventAggregator;

  CreatePlanUseCase({
    required this.generatorService,
    required this.scheduleAlgorithm,
    required this.planRepository,
    required this.taskRepository,
    required this.unifiedEventAggregator,
  });

  Future<Plan> call(Map<String, dynamic> input) async {
    final jsonString = await generatorService.generatePlanJson(input);
    print('JSON string from generator: $jsonString');

    final json = jsonDecode(jsonString);
    print('Parsed JSON: $json');




    final id = const Uuid().v4();
    final plan = Plan(
      id: id,
      title: input['goal'],
      startDate: DateTime.now(),
      endDate: DateTime.now().add(const Duration(days: 7)),
      age: input['age'] ?? 21,
      budget: input['budget'] ?? 'low',
      experience: input['experience'] ?? '',
      timePercentage: input['availability'] ?? 50,
      intensity: input['intensity'] ?? 'Normal',
    );

    await planRepository.addPlan(plan);

    final tasks = _parseTasks(json, plan.id);
    print('Parsed tasks count: ${tasks.length}');

    final now = DateTime.now();
    final weekStart = plan.startDate;
    final weekEnd = plan.endDate;
    final existingEvents = await unifiedEventAggregator.getEventsBetween(weekStart, weekEnd);

    final scheduledTasks = await scheduleAlgorithm.scheduleTasks(plan, tasks, existingEvents);

    final notifier = getIt<CalendarNotifier>();
    for (var task in scheduledTasks) {
      await notifier.addTodo(task);
      await taskRepository.updateTask(task);
    }

    return plan;
  }

  List<TodoTask> _parseTasks(Map json, String planId) {
    final tasks = <TodoTask>[];

    // 1. Находим основной массив: 'roadmap' или 'subgoals' (на верхнем уровне или внутри 'output')
    var mainArray = json['roadmap'] ?? json['subgoals'];
    if (mainArray == null && json.containsKey('output')) {
      mainArray = json['output']['roadmap'] ?? json['output']['subgoals'];
    }

    if (mainArray is List) {
      for (var item in mainArray) {
        // 2. Внутри item — или массив 'tasks', или сам item является subgoal
        var itemTasks = item['tasks'] ?? [item]; // Если нет 'tasks' — считаем item subgoal

        for (var taskJson in itemTasks) {
          // 3. Извлекаем поля: title/Subgoal, description/Description, repeat, minutes_to_complete
          String title = taskJson['title'] ?? taskJson['Subgoal'] ?? 'Untitled Task';
          String content = taskJson['description'] ?? taskJson['Description'] ?? '';

          // 4. Чистим content от префикса "Description: " (если есть)
          content = content.replaceFirst(RegExp(r'^Description:\s*', caseSensitive: false), '').trim();

          int duration = (taskJson['minutes_to_complete'] ?? 60).toInt();
          int repeat = taskJson['repeat'] ?? 1;

          tasks.add(TodoTask(
            id: const Uuid().v4(),
            title: title,
            content: content,
            planId: planId,
            duration: duration,
            repeat: repeat,
            startTime: DateTime.now(), // заглушка, обновится в schedule
            endTime: DateTime.now().add(const Duration(hours: 1)),
          ));
        }
      }
    }

    print('Parsed in _parsedTasks ${tasks.length} tasks from LLM JSON');
    return tasks;
  }
}