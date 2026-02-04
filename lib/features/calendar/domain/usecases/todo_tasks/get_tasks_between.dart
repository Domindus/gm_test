import 'package:goal_master/core/domain/entities/todo_task.dart';
import 'package:goal_master/core/domain/repositories/todo_task_repository.dart';

class GetTasksBetween {
  final TodoTaskRepository repository;
  GetTasksBetween(this.repository);
  Future<List<TodoTask>> call(DateTime start, DateTime end) => repository.getTasksBetween(start, end);
}