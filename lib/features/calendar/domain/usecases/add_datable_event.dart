import 'package:goal_master/core/domain/entities/datable_event.dart';
import 'package:goal_master/features/calendar/domain/repositories/calendar_repository.dart';

class AddDatableEvent {
  final CalendarRepository repository;

  AddDatableEvent(this.repository);

  Future<void> call(DatableEvent event) {
    return repository.addEvent(event);
  }
}