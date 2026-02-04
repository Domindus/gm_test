import 'package:goal_master/core/domain/entities/todo_task.dart';

abstract class TodoTaskRepository {
  Future<void> addTask(TodoTask task);
  Future<void> updateTask(TodoTask task);
  Future<void> deleteTask(String id);
  Future<TodoTask?> getTaskById(String id);
  Future<List<TodoTask>> getTasksByPlanId(String planId);
  Future<void> deleteTasksByPlanId(String planId);

  Future<List<TodoTask>> getTasksForDay(DateTime date);
  Future<List<TodoTask>> getTasksForMonth(DateTime date);
  Future<List<TodoTask>> getTasksBetween(DateTime start, DateTime end);
}