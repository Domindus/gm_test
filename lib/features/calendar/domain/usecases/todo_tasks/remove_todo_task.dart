import 'package:goal_master/core/domain/repositories/todo_task_repository.dart';

class RemoveTodoTask {
  final TodoTaskRepository repository;
  RemoveTodoTask(this.repository);
  Future<void> call(String id) => repository.deleteTask(id);
}