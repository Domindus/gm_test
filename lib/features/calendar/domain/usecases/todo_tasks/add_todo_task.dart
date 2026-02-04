import 'package:goal_master/core/domain/entities/todo_task.dart';
import 'package:goal_master/core/domain/repositories/todo_task_repository.dart';

class AddTodoTask {
  final TodoTaskRepository repository;
  AddTodoTask(this.repository);
  Future<void> call(TodoTask task) => repository.addTask(task);
}