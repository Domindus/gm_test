import 'package:goal_master/core/domain/domain.dart';
import 'package:goal_master/features/add_event/domain/repositories/calendar_event_repository.dart';
import 'package:goal_master/features/calendar/domain/repositories/calendar_repository.dart';

class GetEventsForDay {
  final CalendarRepository datableRepo;
  final CalendarEventRepository calendarRepo;

  GetEventsForDay(this.datableRepo, this.calendarRepo);

  Future<List<SimpleEvent>> call(DateTime day) async {
    final datableFuture = datableRepo.getEventsForDay(day);
    final calendarFuture = calendarRepo.getEventsForDay(day);

    final datable = await datableFuture;
    final calendar = await calendarFuture;

    return [...datable, ...calendar.cast<SimpleEvent>()];
  }
}