import 'package:goal_master/core/domain/entities/simple_event.dart';
import 'package:goal_master/core/domain/entities/todo_task.dart';
import 'package:goal_master/core/domain/services/schedule_algorithm.dart';
import 'package:goal_master/features/add_plan/domain/entities/plan.dart';
import 'package:uuid/uuid.dart';

class TimeRange {
  final DateTime start;
  final DateTime end;

   TimeRange(this.start, this.end) {
    if (start.isAfter(end)) {
      throw Exception('Start time must not be after end time.');
    }
  }

  @override
  String toString() => '[$start — $end]';
}

class BasicScheduleAlgorithmImpl implements ScheduleAlgorithm {

  @override
  Future<List<TodoTask>> scheduleTasks(
      Plan plan,
      List<TodoTask> tasks,
      List<SimpleEvent> existingEvents,
      ) async {
    final result = <TodoTask>[];
    final accumulatedEvents = <SimpleEvent>[...existingEvents];

    final days = List.generate(
      7,
          (i) => DateTime(
        plan.startDate.year,
        plan.startDate.month,
        plan.startDate.day + i,
      ),
    );

    for (final task in tasks) {
      for (int i = 0; i < task.repeat; i++) {
        final slot = _findSlotForTask(
          days: days,
          events: accumulatedEvents,
          eventDurationMinutes: task.duration,
        );

        if (slot == null) break;

        final newTask = TodoTask(
          id: const Uuid().v4(),
          title: task.title,
          startTime: slot,
          endTime: slot.add(Duration(minutes: task.duration)),
          duration: task.duration,
          repeat: 1,
          planId: task.planId,
          isCompleted: false,
        );

        result.add(newTask);
        accumulatedEvents.add(newTask);
      }
    }

    return result;
  }

  DateTime? _findSlotForTask({
    required List<DateTime> days,
    required List<SimpleEvent> events,
    required int eventDurationMinutes,
    int longBufferMinutes = 30,
    int shortBufferMinutes = 5,
  }) {
    final sortedDays = _sortDaysByFreedom(
      days: days,
      events: events,
      blockedProvider: _blockedRangesForDay,
    );

    for (final day in sortedDays) {
      final slot = _findFreeSlotInDay(
        day: day,
        events: events,
        blockedRanges: _blockedRangesForDay(day),
        eventDurationMinutes: eventDurationMinutes,
        longBufferMinutes: longBufferMinutes,
        shortBufferMinutes: shortBufferMinutes,
      );

      if (slot != null) {
        return slot;
      }
    }

    return null;
  }

  DateTime? _findFreeSlotInDay({
    required DateTime day,
    required List<SimpleEvent> events,
    required List<TimeRange> blockedRanges,
    required int eventDurationMinutes,
    required int longBufferMinutes,
    required int shortBufferMinutes,
  }) {
    if (eventDurationMinutes <= 0) return null;

    final dayStart = DateTime(day.year, day.month, day.day);
    final dayEnd = dayStart.add(const Duration(days: 1));
    final now = DateTime.now();

    final occupied = <TimeRange>[...blockedRanges];

    for (final event in events.where((e) => _sameDay(e.startTime, day))) {
      final duration =
          event.endTime.difference(event.startTime).inMinutes;

      final buffer =
      duration < 20 ? shortBufferMinutes : longBufferMinutes;

      occupied.add(
        TimeRange(
          event.startTime.subtract(Duration(minutes: buffer)),
          event.endTime.add(Duration(minutes: buffer)),
        ),
      );
    }

    final merged = _mergeOverlappingRanges(occupied);

    DateTime current = dayStart;

    if (_sameDay(day, now) && current.isBefore(now)) {
      current = now;
    }

    for (final range in merged) {
      if (range.end.isBefore(dayStart) || range.start.isAfter(dayEnd)) {
        continue;
      }

      final blockStart =
      range.start.isBefore(dayStart) ? dayStart : range.start;
      final blockEnd =
      range.end.isAfter(dayEnd) ? dayEnd : range.end;

      if (_canFit(current, blockStart, eventDurationMinutes)) {
        return current;
      }

      if (blockEnd.isAfter(current)) {
        current = blockEnd;
      }
    }

    if (_canFit(current, dayEnd, eventDurationMinutes)) {
      return current;
    }

    return null;
  }

  List<TimeRange> _blockedRangesForDay(
      DateTime day, {
        List<TimeRange>? customBlockedRanges,
      }) {
    final dayStart = DateTime(day.year, day.month, day.day);
    final dayEnd = dayStart.add(const Duration(days: 1));

    if (customBlockedRanges == null || customBlockedRanges.isEmpty) {
      return [
        TimeRange(
          dayStart,
          dayStart.add(const Duration(hours: 8)),
        ),
      ];
    }

    final normalized = <TimeRange>[];

    for (final range in customBlockedRanges) {
      if (range.end.isBefore(dayStart) || range.start.isAfter(dayEnd)) {
        continue;
      }

      final start =
      range.start.isBefore(dayStart) ? dayStart : range.start;
      final end =
      range.end.isAfter(dayEnd) ? dayEnd : range.end;

      if (start.isBefore(end)) {
        normalized.add(TimeRange(start, end));
      }
    }

    return normalized;
  }

  List<TimeRange> _mergeOverlappingRanges(List<TimeRange> ranges) {
    if (ranges.isEmpty) return [];

    final sorted = List<TimeRange>.from(ranges)
      ..sort((a, b) => a.start.compareTo(b.start));

    final merged = <TimeRange>[];
    var current = sorted.first;

    for (int i = 1; i < sorted.length; i++) {
      final next = sorted[i];
      if (next.start.isBefore(current.end) ||
          next.start.isAtSameMomentAs(current.end)) {
        current = TimeRange(
          current.start,
          next.end.isAfter(current.end) ? next.end : current.end,
        );
      } else {
        merged.add(current);
        current = next;
      }
    }

    merged.add(current);
    return merged;
  }

  bool _canFit(DateTime start, DateTime limit, int minutes) {
    return start.add(Duration(minutes: minutes)).isBefore(limit);
  }

  int _dayLoadMinutes({
    required DateTime day,
    required List<SimpleEvent> events,
    required List<TimeRange> blockedRanges,
  }) {
    int load = 0;

    for (final e in events.where((e) => _sameDay(e.startTime, day))) {
      load += e.endTime.difference(e.startTime).inMinutes;
    }

    for (final block in blockedRanges) {
      load += block.end.difference(block.start).inMinutes;
    }

    return load;
  }

  List<DateTime> _sortDaysByFreedom({
    required List<DateTime> days,
    required List<SimpleEvent> events,
    required List<TimeRange> Function(DateTime day) blockedProvider,
  }) {
    final sorted = List<DateTime>.from(days);

    sorted.sort((a, b) {
      final loadA = _dayLoadMinutes(
        day: a,
        events: events,
        blockedRanges: blockedProvider(a),
      );
      final loadB = _dayLoadMinutes(
        day: b,
        events: events,
        blockedRanges: blockedProvider(b),
      );
      return loadA.compareTo(loadB);
    });

    return sorted;
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}