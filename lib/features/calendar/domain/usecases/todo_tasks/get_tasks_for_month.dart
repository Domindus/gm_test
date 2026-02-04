import 'package:goal_master/core/domain/entities/todo_task.dart';
import 'package:goal_master/core/domain/repositories/todo_task_repository.dart';

class GetTasksForMonth {
  final TodoTaskRepository repository;
  GetTasksForMonth(this.repository);
  Future<List<TodoTask>> call(DateTime date) => repository.getTasksForMonth(date);
}