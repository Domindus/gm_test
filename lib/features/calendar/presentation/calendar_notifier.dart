import 'package:flutter/foundation.dart';
import 'package:goal_master/core/domain/domain.dart';
import 'package:goal_master/features/add_event/domain/entities/calendar_event.dart';
import 'package:goal_master/features/calendar/domain/usecases/todo_tasks/todo_tasks_usecases.dart';
import 'package:goal_master/features/calendar/domain/usecases/usecases.dart';


class CalendarNotifier extends ChangeNotifier {
  final GetEventsForDay getEventsForDay;
  final GetEventsForMonth getEventsForMonth;
  final GetEventsBetween getEventsBetween;
  final AddCalendarEvent addCalendarEvent;
  final AddDatableEvent addDatableEvent;
  final UpdateDatableEvent updateDatableEvent;
  final UpdateCalendarEvent updateCalendarEvent;
  final RemoveEvent removeEventUseCase;
  final GetTasksForDay getTasksForDay;
  final GetTasksForMonth getTasksForMonth;
  final GetTasksBetween getTasksBetween;
  final AddTodoTask addTodoTask;
  final UpdateTodoTask updateTodoTask;
  final RemoveTodoTask removeTodoTask;

  Map<DateTime, List<SimpleEvent>> events = {};
  DateTime selectedDay = DateTime.now();

  CalendarNotifier({
    required this.getEventsForDay,
    required this.getEventsForMonth,
    required this.getEventsBetween,
    required this.addDatableEvent,
    required this.addCalendarEvent,
    required this.updateDatableEvent,
    required this.updateCalendarEvent,
    required this.removeEventUseCase,
    required this.getTasksForDay,
    required this.getTasksForMonth,
    required this.getTasksBetween,
    required this.addTodoTask,
    required this.updateTodoTask,
    required this.removeTodoTask,
  });

  Future<void> loadDay(DateTime day) async {
    selectedDay = day;
    final eventsList = await getEventsForDay(day);
    final tasks = await getTasksForDay(day);
    events[_normalize(day)] = [...eventsList, ...tasks];
    notifyListeners();
  }

  Future<void> loadMonth(DateTime month) async {
    final monthStart = DateTime(month.year, month.month, 1);
    final monthEnd = DateTime(month.year, month.month + 1, 0);
    for (var day = monthStart; day.isBefore(monthEnd.add(const Duration(days: 1))); day = day.add(const Duration(days: 1))) {
      events.remove(_normalize(day));
    }

    final eventsList = await getEventsForMonth(month);
    final tasks = await getTasksForMonth(month);
    final allItems = [...eventsList, ...tasks];

    final Map<DateTime, List<SimpleEvent>> grouped = {};

    for (final e in allItems) {
      DateTime dayKey;
      if (e is DatableEvent) {
        dayKey = _normalize(e.startTime);
      } else if(e is TodoTask){
        dayKey = _normalize(e.startTime);
      }
      else if (e is CalendarEvent) {
        dayKey = _normalize(e.dateTime);
      } else {
        continue;
      }

      grouped.putIfAbsent(dayKey, () => []);
      grouped[dayKey]!.add(e);
    }

    events.addAll(grouped);
    notifyListeners();
  }

  Future<void> loadBetween(DateTime start, DateTime end) async {
    for (var day = start; day.isBefore(end.add(const Duration(days: 1))); day = day.add(const Duration(days: 1))) {
      events.remove(_normalize(day));
    }

    final eventsList = await getEventsBetween(start, end);
    final tasks = await getTasksBetween(start, end);
    final allItems = [...eventsList, ...tasks];

    final Map<DateTime, List<SimpleEvent>> grouped = {};

    for (final e in allItems) {
      DateTime dayKey;
      if (e is DatableEvent) {
        dayKey = _normalize(e.startTime);
      } else if(e is TodoTask){
        dayKey= _normalize(e.startTime);
      }
      else if (e is CalendarEvent) {
        dayKey = _normalize(e.dateTime);
      } else {
        continue;
      }

      grouped.putIfAbsent(dayKey, () => []);
      grouped[dayKey]!.add(e);
    }

    events.addAll(grouped);
    notifyListeners();
  }

  Future<void> addDatable(DatableEvent event) async {
    await addDatableEvent(event);
    await loadDay(event.startTime);
  }

  Future<void> addCalendar(CalendarEvent event) async {
    await addCalendarEvent(event);
    await loadDay(event.dateTime);
  }

  Future<void> updateDatable(DatableEvent event) async {
    await updateDatableEvent(event);
    await loadDay(event.startTime);
  }

  Future<void> updateCalendar(CalendarEvent event) async {
    await updateCalendarEvent(event);
    await loadDay(event.dateTime);
  }

  Future<void> removeEvent(String id) async {
    await removeEventUseCase(id);
    await loadDay(selectedDay);
  }

  Future<void> addTodo(TodoTask task) async {
    await addTodoTask(task);
    await loadDay(task.startTime);
  }

  Future<void> updateTodo(TodoTask task) async {
    await updateTodoTask(task);
    await loadDay(task.startTime);
  }

  Future<void> removeTodo(String id) async {
    await removeTodoTask(id);
    await loadDay(selectedDay);
  }

  Future<List<TodoTask>> getTodoForDay(DateTime day) async {
    await loadDay(day);
    return getTasksForDay(day);
  }

  Future<List<TodoTask>> getTodoBetween(DateTime start, DateTime end) async {
    await loadBetween(start, end);
    return getTasksBetween(start, end);
  }

  DateTime _normalize(DateTime d) => DateTime(d.year, d.month, d.day);

  List<SimpleEvent> eventsOf(DateTime day) => events[_normalize(day)] ?? [];
}