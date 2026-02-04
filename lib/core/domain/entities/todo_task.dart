import 'package:goal_master/core/domain/entities/datable_event.dart';
import 'package:goal_master/core/hive_type_ids.dart';
import 'package:hive/hive.dart';

part 'todo_task.g.dart';

@HiveType(typeId: HiveTypeId.todoTask)
class TodoTask extends DatableEvent {
  @HiveField(5)
  final bool isCompleted;

  @HiveField(6)
  final String planId;

  @HiveField(7)
  final int duration;

  @HiveField(8)
  final int repeat;

  TodoTask({
    required super.id,
    required super.title,
    super.content,
    required super.startTime,
    required super.endTime,
    this.isCompleted = false,
    required this.planId,
    this.duration = 60,
    this.repeat = 1,
  });

  TodoTask copyWith({
    String? id,
    String? title,
    String? content,
    bool? isCompleted,
    String? planId,
    int? duration,
    int? repeat,
    DateTime? startTime,
    DateTime? endTime,
  }) {
    return TodoTask(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      isCompleted: isCompleted ?? this.isCompleted,
      planId: planId ?? this.planId,
      duration: duration ?? this.duration,
      repeat: repeat ?? this.repeat,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
    );
  }

  @override
  String toString() =>
      'TodoTask(id: $id, title: $title, isCompleted: $isCompleted, planId: $planId, duration: $duration, repeat: $repeat)';
}