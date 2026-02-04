import 'package:goal_master/core/domain/domain.dart';
import 'package:goal_master/features/calendar/domain/repositories/calendar_repository.dart';

class UpdateDatableEvent {
  final CalendarRepository repository;

  UpdateDatableEvent(this.repository);

  Future<void> call(DatableEvent event) {
    return repository.updateEvent(event);
  }
}