import 'package:goal_master/core/hive_type_ids.dart';
import 'package:hive/hive.dart';

part 'plan.g.dart';

@HiveType(typeId: HiveTypeId.plan)
class Plan {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final DateTime startDate;

  @HiveField(3)
  final DateTime endDate;

  @HiveField(4)
  final List<String> taskIds;

  @HiveField(5)
  final List<String> calendarEventIds;

  @HiveField(6)
  final int age; // Будет браться из профиля/опросника в будущем

  @HiveField(7)
  final String budget;

  @HiveField(8)
  final String experience;

  @HiveField(9)
  final double timePercentage;

  @HiveField(10)
  final String intensity;

  Plan({
    required this.id,
    required this.title,
    required this.startDate,
    required this.endDate,
    this.taskIds = const [],
    this.calendarEventIds = const [],
    required this.age,
    required this.budget,
    required this.experience,
    required this.timePercentage,
    required this.intensity,
  });

  //region copyWith — полезен для state management (Bloc/Riverpod)
  // и обновлений без создания объекта с нуля

  Plan copyWith({
    String? id,
    String? title,
    DateTime? startDate,
    DateTime? endDate,
    List<String>? taskIds,
    List<String>? calendarEventIds,
    int? age,
    String? budget,
    String? experience,
    double? timePercentage,
    String? intensity,
  }) {
    return Plan(
      id: id ?? this.id,
      title: title ?? this.title,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      taskIds: taskIds ?? List<String>.from(this.taskIds),
      calendarEventIds: calendarEventIds ?? List<String>.from(this.calendarEventIds),
      age: age ?? this.age,
      budget: budget ?? this.budget,
      experience: experience ?? this.experience,
      timePercentage: timePercentage ?? this.timePercentage,
      intensity: intensity ?? this.intensity,
    );
  }
//endregion

  @override
  String toString() =>
      'Plan(id: $id, title: $title, start: $startDate, end: $endDate, taskIds: ${taskIds.length}, events: ${calendarEventIds.length}, age: $age)';
}