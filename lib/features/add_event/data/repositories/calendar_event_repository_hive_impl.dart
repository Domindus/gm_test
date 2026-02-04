import 'package:get_it/get_it.dart';
import 'package:goal_master/core/data/mixins/event_date_filter_mixin.dart';
import 'package:goal_master/features/add_event/domain/entities/calendar_event.dart';
import 'package:goal_master/features/add_event/domain/repositories/calendar_event_repository.dart';
import 'package:hive_flutter/hive_flutter.dart';

class CalendarEventRepositoryHiveImpl with EventDateFilterMixin<CalendarEvent> implements CalendarEventRepository {

  final Box<CalendarEvent> _box;

  CalendarEventRepositoryHiveImpl() : _box = GetIt.instance<Box<CalendarEvent>>();

  @override
  Future<void> addEvent(CalendarEvent event) async {
    await _box.put(event.id, event);
  }

  @override
  Future<List<CalendarEvent>> getAllEvents() async {
    return _box.values.toList();
  }

  @override
  Future<void> removeEvent(String id) async {
    await _box.delete(id);
  }

  @override
  Future<void> clear() async {
    await _box.clear();
  }

  @override
  Future<void> updateEvent(CalendarEvent event) async {
    if (!_box.containsKey(event.id)) {
      throw Exception('Event not found');
    }
    await _box.put(event.id, event);
  }

  @override
  Future<CalendarEvent?> getEventById(String id) async {
    return _box.get(id);
  }

  @override
  Future<List<CalendarEvent>> getEventsForDay(DateTime date) async {
    final all = _box.values;
    return filterByDay(all, date, (e) => e.dateTime).toList();
  }

  @override
  Future<List<CalendarEvent>> getEventsForMonth(DateTime date) async {
    final all = _box.values;
    return filterByMonth(all, date, (e) => e.dateTime).toList();
  }

  @override
  Future<List<CalendarEvent>> getEventsBetween(DateTime start, DateTime end) async {
    final all = _box.values;
    return filterBetween(all, start, end, (e) => e.dateTime).toList();
  }

  
  
}