import 'package:goal_master/core/domain/entities/datable_event.dart';
import 'package:goal_master/features/calendar/domain/repositories/calendar_repository.dart';

class AddEvent {
  final CalendarRepository repository;

  AddEvent(this.repository);

  Future<void> call(DatableEvent event) {
    return repository.addEvent(event);
  }
}