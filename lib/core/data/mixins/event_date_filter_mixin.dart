import 'package:goal_master/core/domain/entities/simple_event.dart';

mixin EventDateFilterMixin<T extends SimpleEvent> {
  Iterable<T> filterByDay(Iterable<T> events, DateTime day, DateTime Function(T) getDate) {
    final targetDay = DateTime(day.year, day.month, day.day);
    return events
        .where((e) {
      final eventDay = DateTime(getDate(e).year, getDate(e).month, getDate(e).day);
      return eventDay == targetDay;
    })
        .toList()
      ..sort((a, b) => getDate(a).compareTo(getDate(b)));
  }

  Iterable<T> filterByMonth(Iterable<T> events, DateTime month, DateTime Function(T) getDate) {
    final targetMonth = DateTime(month.year, month.month);
    return events
        .where((e) {
      final eventMonth = DateTime(getDate(e).year, getDate(e).month);
      return eventMonth == targetMonth;
    })
        .toList()
      ..sort((a, b) => getDate(a).compareTo(getDate(b)));
  }

  Iterable<T> filterBetween(Iterable<T> events, DateTime start, DateTime end, DateTime Function(T) getDate) {
    return events
        .where((e) =>
    getDate(e).isAfter(start.subtract(const Duration(seconds: 1))) &&
        getDate(e).isBefore(end.add(const Duration(seconds: 1))))
        .toList()
      ..sort((a, b) => getDate(a).compareTo(getDate(b)));
  }
}