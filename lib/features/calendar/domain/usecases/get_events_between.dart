import 'package:goal_master/core/domain/domain.dart';
import 'package:goal_master/features/add_event/domain/repositories/calendar_event_repository.dart';
import 'package:goal_master/features/calendar/domain/repositories/calendar_repository.dart';

class GetEventsBetween {
  final CalendarRepository datableRepo;
  final CalendarEventRepository calendarRepo;

  GetEventsBetween(this.datableRepo, this.calendarRepo );

  Future<List<SimpleEvent>> call(DateTime start, DateTime end) async {
    final datableFuture = datableRepo.getEventsBetween(start, end);
    final calendarFuture = calendarRepo.getEventsBetween(start, end);

    final datable = await datableFuture;
    final calendar = await calendarFuture;

    return [...datable, ...calendar];
  }


}