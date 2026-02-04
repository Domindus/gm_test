import 'package:goal_master/core/domain/domain.dart';
import 'package:goal_master/core/domain/entities/datable_event.dart';
import 'package:goal_master/features/add_event/domain/entities/calendar_event.dart';

class MockEventStorage {
  static final List<SimpleEvent> events =  [
    CalendarEvent(id: '1', title: 'Calendar event mock', dateTime: DateTime.now().add(const Duration(days: 1))),
    DatableEvent(id: "2", title: "Datable event mock", startTime: DateTime.now().add(const Duration(days: 1)), endTime: DateTime.now().add(Duration(days: 1, hours:2)))
  ];
}