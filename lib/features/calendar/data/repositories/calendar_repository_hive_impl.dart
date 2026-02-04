import 'package:get_it/get_it.dart';
import 'package:goal_master/core/data/mixins/event_date_filter_mixin.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:goal_master/core/domain/entities/entities.dart';
import 'package:goal_master/features/calendar/domain/repositories/calendar_repository.dart';


class CalendarRepositoryHiveImpl with EventDateFilterMixin<DatableEvent> implements CalendarRepository {
  final Box<DatableEvent> _box;

  CalendarRepositoryHiveImpl() : _box = GetIt.instance<Box<DatableEvent>>();

  @override
  Future<void> addEvent(DatableEvent event) async {
    await _box.put(event.id, event);
  }

  @override
  Future<void> updateEvent(DatableEvent event) async {
    if (!_box.containsKey(event.id)) {
      throw Exception('Event not found');
    }
    await _box.put(event.id, event);
  }

  @override
  Future<void> removeEvent(String id) async {
    await _box.delete(id);
  }

  @override
  Future<DatableEvent?> getEventById(String id) async {
    return _box.get(id);
  }

  @override
  Future<List<DatableEvent>> getEventsForDay(DateTime date) async {
    final all = _box.values;
    return filterByDay(all, date, (e) => e.startTime).toList();
  }

  @override
  Future<List<DatableEvent>> getEventsForMonth(DateTime date) async {
    final all = _box.values;
    return filterByMonth(all, date, (e) => e.startTime).toList();
  }

  @override
  Future<List<DatableEvent>> getEventsBetween(DateTime start, DateTime end) async {
    final all = _box.values;
    return filterBetween(all, start, end, (e) => e.startTime).toList();
  }




}