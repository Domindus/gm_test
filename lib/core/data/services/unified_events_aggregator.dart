import 'package:goal_master/app/di/di.dart';
import 'package:goal_master/core/domain/entities/simple_event.dart';
import 'package:goal_master/core/domain/repositories/todo_task_repository.dart';
import 'package:goal_master/features/calendar/domain/repositories/calendar_repository.dart';
import 'package:goal_master/features/add_event/domain/repositories/calendar_event_repository.dart';

class UnifiedEventAggregator {
  final CalendarRepository _datableRepo = getIt<CalendarRepository>();
  final CalendarEventRepository _calendarRepo = getIt<CalendarEventRepository>();
  final TodoTaskRepository _todoTaskRepository = getIt<TodoTaskRepository>();

  Future<List<SimpleEvent>> getEventsForDay(DateTime date) async {
    final datable = await _datableRepo.getEventsForDay(date);
    final calendar = await _calendarRepo.getEventsForDay(date);
    final todo = await _todoTaskRepository.getTasksForDay(date);
    return [...datable, ...calendar, ...todo];
  }

  Future<List<SimpleEvent>> getEventsForMonth(DateTime date) async {
    final datable = await _datableRepo.getEventsForMonth(date);
    final calendar = await _calendarRepo.getEventsForMonth(date);
    final todo = await _todoTaskRepository.getTasksForMonth(date);
    return [...datable, ...calendar, ...todo];
  }

  Future<List<SimpleEvent>> getEventsBetween(DateTime start, DateTime end) async {
    final datable = await _datableRepo.getEventsBetween(start, end);
    final calendar = await _calendarRepo.getEventsBetween(start, end);
    final todo = await _todoTaskRepository.getTasksBetween(start, end);
    return [...datable, ...calendar, ...todo];
  }
}