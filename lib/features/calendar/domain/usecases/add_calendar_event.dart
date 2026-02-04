import 'package:goal_master/features/add_event/domain/entities/entities.dart';
import 'package:goal_master/features/add_event/domain/repositories/calendar_event_repository.dart';

class AddCalendarEvent {
  final CalendarEventRepository repository;

  AddCalendarEvent(this.repository);

  Future<void> call(CalendarEvent event) {
    return repository.addEvent(event);
  }
}