import 'package:goal_master/core/domain/domain.dart';
import 'package:goal_master/core/hive_type_ids.dart';
import 'package:hive/hive.dart';

part 'calendar_event.g.dart';

@HiveType(typeId: HiveTypeId.calendarEvent)
class CalendarEvent implements SimpleEvent{

  @HiveField(0)
  @override
  final String id;
  
  @HiveField(1)
  @override
  final String title;
  
  @HiveField(2)
  final DateTime dateTime;

  @override
  DateTime get startTime => this.dateTime;

  @override
  DateTime get endTime => this.dateTime;

  const CalendarEvent({
    required this.id,
    required this.title,
    required this.dateTime,
  });

  CalendarEvent copyWith({
    String? id,
    String? title,
    DateTime? dateTime,
  }) {
    return CalendarEvent(
      id: id ?? this.id,
      title: title ?? this.title,
      dateTime: dateTime ?? this.dateTime,
    );
  }

  @override
  String toString() => 'CalendarEvent(id: $id, title: $title, dateTime: $dateTime)';

  @override
  String getInfo() {
    return "$title: ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}";
  }
}