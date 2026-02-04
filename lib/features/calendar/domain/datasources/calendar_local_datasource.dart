import 'package:goal_master/core/domain/domain.dart';
import 'package:goal_master/core/domain/entities/datable_event.dart';

abstract class CalendarLocalDatasource {
  Future<void> addEvent(DatableEvent event);
  Future<void> removeEvent(int id);
  Future<List<SimpleEvent>> getEventsForDay(DateTime date);
  Future<List<SimpleEvent>> getEventsForMonth(DateTime date);
}