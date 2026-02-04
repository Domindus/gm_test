import 'package:goal_master/core/domain/domain.dart';
import 'package:goal_master/core/hive_type_ids.dart';
import 'package:hive/hive.dart';

part 'datable_event.g.dart';

@HiveType(typeId: HiveTypeId.datableEvent)
class DatableEvent implements SimpleEvent{

  @HiveField(0)
  @override
  final String id;

  @HiveField(1)
  @override
  final String title;

  @HiveField(2)
  @override
  final DateTime startTime;

  @HiveField(3)
  @override
  final DateTime endTime;

  @HiveField(4)
  final String? content;


  const DatableEvent({
    required this.id,
    required this.title,
    required this.startTime,
    required this.endTime,
    this.content
  });

  @override
  String getInfo() {
    final start = "${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}";
    final end = "${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}";
    return "$title: $start - $end";
  }


}