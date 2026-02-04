import 'package:goal_master/app/di/di.dart';
import 'package:goal_master/core/data/mixins/event_date_filter_mixin.dart';
import 'package:hive/hive.dart';
import 'package:goal_master/core/domain/entities/todo_task.dart';
import 'package:goal_master/core/domain/repositories/todo_task_repository.dart';

class TodoTaskRepositoryHiveImpl with EventDateFilterMixin<TodoTask> implements TodoTaskRepository {
  final Box<TodoTask> _box;

  TodoTaskRepositoryHiveImpl() : _box = getIt<Box<TodoTask>>();

  @override
  Future<void> addTask(TodoTask task) async {
    await _box.put(task.id, task);
  }

  @override
  Future<void> updateTask(TodoTask task) async {
    await _box.put(task.id, task);
  }

  @override
  Future<void> deleteTask(String id) async {
    await _box.delete(id);
  }

  @override
  Future<TodoTask?> getTaskById(String id) async {
    return _box.get(id);
  }

  @override
  Future<List<TodoTask>> getTasksByPlanId(String planId) async {
    return _box.values.where((task) => task.planId == planId).toList();
  }

  @override
  Future<void> deleteTasksByPlanId(String planId) async {
    final keys = _box.values
        .where((task) => task.planId == planId)
        .map((task) => task.id)
        .toList();
    await _box.deleteAll(keys);
  }

  @override
  Future<List<TodoTask>> getTasksForDay(DateTime date) async {
    final all = _box.values;
    return filterByDay(all, date, (e) => e.startTime).toList();
  }


  @override
  Future<List<TodoTask>> getTasksForMonth(DateTime date) async {
    final all = _box.values;
    return filterByMonth(all, date, (e) => e.startTime).toList();
  }

  @override
  Future<List<TodoTask>> getTasksBetween(DateTime start, DateTime end) async {
    final all = _box.values;
    return filterBetween(all, start, end, (e) => e.startTime).toList();
  }
}