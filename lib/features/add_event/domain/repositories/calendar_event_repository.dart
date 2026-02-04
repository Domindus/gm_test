import '../entities/calendar_event.dart';

abstract class CalendarEventRepository {
  Future<void> addEvent(CalendarEvent event);
  Future<void> updateEvent(CalendarEvent event);
  Future<void> removeEvent(String id);
  Future<CalendarEvent?> getEventById(String id);
  Future<List<CalendarEvent>> getAllEvents();
  Future<List<CalendarEvent>> getEventsForDay(DateTime date);
  Future<List<CalendarEvent>> getEventsForMonth(DateTime date);
  Future<List<CalendarEvent>> getEventsBetween(DateTime start, DateTime end);
  Future<void> clear();
}