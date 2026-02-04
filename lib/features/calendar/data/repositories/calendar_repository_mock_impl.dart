// import 'package:goal_master/core/data/mock/mock_event_storage.dart';
// import 'package:goal_master/core/domain/domain.dart';
// import 'package:goal_master/features/add_event/domain/entities/calendar_event.dart';
// import 'package:goal_master/features/calendar/domain/repositories/calendar_repository.dart';

// class CalendarRepositoryMockImpl implements CalendarRepository {
//
//   final List<SimpleEvent> _storage = MockEventStorage.events;
//
//   @override
//   Future<void> addEvent(DatableEvent event) async {
//     _storage.add(event);
//   }
//
//   @override
//   Future<void> removeEvent(String id) async {
//     _storage.removeWhere((e) => e.id == id);
//   }
//
//   @override
//   Future<List<SimpleEvent>> getEventsForDay(DateTime date) async {
//     final targetDay = DateTime(date.year, date.month, date.day);
//
//     return _storage.where((event) {
//       if (event is CalendarEvent) {
//         final eventDay = DateTime(event.dateTime.year, event.dateTime.month, event.dateTime.day);
//         return eventDay == targetDay;
//       } else if (event is DatableEvent) {
//         final eventDay = DateTime(event.startTime.year, event.startTime.month, event.startTime.day);
//         return eventDay == targetDay;
//       }
//       return false;
//     }).toList();
//   }
//
//   @override
//   Future<List<SimpleEvent>> getEventsForMonth(DateTime date) async {
//     final targetMonth = DateTime(date.year, date.month);
//
//     return _storage.where((event) {
//
//       if(event is CalendarEvent) {
//         final eventMonth = DateTime(event.dateTime.year, event.dateTime.month);
//         return eventMonth == targetMonth;
//       }
//       else if(event is DatableEvent){
//         final eventStartMonth = DateTime(event.startTime.year, event.startTime.month);
//         return eventStartMonth == targetMonth;
//       }
//
//       return false;
//
//     }).toList();
//
//
//   }
//
//   @override
//   Future<DatableEvent?> getEventById(String id) {
//     // TODO: implement getEventById
//     throw UnimplementedError();
//   }
//
//   @override
//   Future<List<SimpleEvent>> getEventsBetween(DateTime start, DateTime end) {
//     // TODO: implement getEventsBetween
//     throw UnimplementedError();
//   }
//
//   @override
//   Future<void> updateEvent(DatableEvent event) {
//     // TODO: implement updateEvent
//     throw UnimplementedError();
//   }
//
//
// }
