import 'package:goal_master/core/hive_type_ids.dart';
import 'package:hive/hive.dart';

import 'calendar_event.dart';
import 'package:uuid/uuid.dart';

part 'calendar_event_with_factory.g.dart';

@HiveType(typeId: HiveTypeId.calendarEventWithFactory)
class CalendarEventWithFactory extends CalendarEvent {
  const CalendarEventWithFactory({
    required super.id,
    required super.title,
    required super.dateTime,
  });

  /// factory для удобного создания с автогенерацией id
  factory CalendarEventWithFactory.create({
    String? id,
    required String title,
    required DateTime dateTime,
  }) {
    final resolvedId = id ?? const Uuid().v4();
    return CalendarEventWithFactory(id: resolvedId, title: title, dateTime: dateTime);
  }


}