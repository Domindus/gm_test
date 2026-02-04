import 'package:goal_master/core/domain/domain.dart';
import 'package:goal_master/features/add_event/domain/repositories/calendar_event_repository.dart';
import 'package:goal_master/features/calendar/domain/repositories/calendar_repository.dart';

class GetEventsForMonth {
  final CalendarRepository datableRepo;
  final CalendarEventRepository calendarRepo;

  GetEventsForMonth(this.datableRepo, this.calendarRepo );

  Future<List<SimpleEvent>> call(DateTime day) async {
    final datableFuture = datableRepo.getEventsForMonth(day);
    final calendarFuture = calendarRepo.getEventsForMonth(day);

    final datable = await datableFuture;
    final calendar = await calendarFuture;

    return [...datable, ...calendar];
  }


}