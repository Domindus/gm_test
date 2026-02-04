import 'package:goal_master/core/domain/entities/todo_task.dart';
import 'package:goal_master/core/domain/repositories/todo_task_repository.dart';

class GetTasksForDay {
  final TodoTaskRepository repository;
  GetTasksForDay(this.repository);
  Future<List<TodoTask>> call(DateTime day) => repository.getTasksForDay(day);
}