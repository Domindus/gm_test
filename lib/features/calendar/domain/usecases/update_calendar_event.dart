import 'package:goal_master/features/add_event/domain/entities/calendar_event.dart';
import 'package:goal_master/features/add_event/domain/repositories/calendar_event_repository.dart';

class UpdateCalendarEvent {
  final CalendarEventRepository repository;

  UpdateCalendarEvent(this.repository);

  Future<void> call(CalendarEvent event) {
    return repository.updateEvent(event);
  }
}