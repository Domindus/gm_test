import 'package:goal_master/core/domain/domain.dart';

abstract class CalendarRepository {
  Future<void> addEvent(DatableEvent event);
  Future<void> updateEvent(DatableEvent event);
  Future<void> removeEvent(String id);
  Future<DatableEvent?> getEventById(String id);
  Future<List<DatableEvent>> getEventsForDay(DateTime date);
  Future<List<DatableEvent>> getEventsForMonth(DateTime date);
  Future<List<DatableEvent>> getEventsBetween(DateTime start, DateTime end);
}