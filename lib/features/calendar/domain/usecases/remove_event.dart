import 'package:goal_master/features/add_event/domain/repositories/calendar_event_repository.dart';
import 'package:goal_master/features/calendar/domain/repositories/calendar_repository.dart';

class RemoveEvent {
  final CalendarRepository datableRepo;
  final CalendarEventRepository calendarRepo;

  const RemoveEvent(this.datableRepo, this.calendarRepo);

  Future<void> call(String id) async {
    // Пробуем удалить из обоих — в одном из них просто ничего не произойдёт
    await datableRepo.removeEvent(id);
    await calendarRepo.removeEvent(id);
  }
}