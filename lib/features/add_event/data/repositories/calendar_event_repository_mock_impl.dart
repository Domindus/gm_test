import 'package:goal_master/core/data/mock/mock_event_storage.dart';
import 'package:goal_master/core/domain/domain.dart';
import 'package:goal_master/features/add_event/domain/repositories/calendar_event_repository.dart';

import '../../domain/entities/calendar_event.dart';

class CalendarEventRepositoryMockImpl implements CalendarEventRepository {
  final List<SimpleEvent> _storage = MockEventStorage.events;

  @override
  Future<void> addEvent(CalendarEvent event) async {
    await Future.delayed(const Duration(milliseconds: 100));
    _storage.add(event);
  }

  @override
  Future<List<CalendarEvent>> getAllEvents() async {
    await Future.delayed(const Duration(milliseconds: 50));
    final List<CalendarEvent> calendarEventsStorage =
    _storage.whereType<CalendarEvent>().toList();

    return List<CalendarEvent>.unmodifiable(calendarEventsStorage);


  }

    @override
  Future<void> clear() async {
    _storage.clear();
  }

  @override
  Future<CalendarEvent?> getEventById(String id) {
    // TODO: implement getEventById
    throw UnimplementedError();
  }

  @override
  Future<List<CalendarEvent>> getEventsForDay(DateTime date) {
    // TODO: implement getEventsForDay
    throw UnimplementedError();
  }

  @override
  Future<List<CalendarEvent>> getEventsForMonth(DateTime date) {
    // TODO: implement getEventsForMonth
    throw UnimplementedError();
  }

  @override
  Future<void> updateEvent(CalendarEvent event) {
    // TODO: implement updateEvent
    throw UnimplementedError();
  }

  @override
  Future<List<CalendarEvent>> getEventsBetween(DateTime start, DateTime end) {
    // TODO: implement getEventsBetween
    throw UnimplementedError();
  }

  @override
  Future<void> removeEvent(String id) {
    // TODO: implement removeEvent
    throw UnimplementedError();
  }
}