import 'package:goal_master/core/domain/domain.dart';
import 'package:goal_master/features/add_plan/domain/entities/plan.dart';

abstract class ScheduleAlgorithm {
  Future<List<TodoTask>> scheduleTasks(
      Plan plan,
      List<TodoTask> tasks,
      List<SimpleEvent> existingEvents,
      );
}