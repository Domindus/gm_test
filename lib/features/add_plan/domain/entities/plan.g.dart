// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plan.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PlanAdapter extends TypeAdapter<Plan> {
  @override
  final int typeId = 3;

  @override
  Plan read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Plan(
      id: fields[0] as String,
      title: fields[1] as String,
      startDate: fields[2] as DateTime,
      endDate: fields[3] as DateTime,
      taskIds: (fields[4] as List).cast<String>(),
      calendarEventIds: (fields[5] as List).cast<String>(),
      age: fields[6] as int,
      budget: fields[7] as String,
      experience: fields[8] as String,
      timePercentage: fields[9] as double,
      intensity: fields[10] as String,
    );
  }

  @override
  void write(BinaryWriter writer, Plan obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.startDate)
      ..writeByte(3)
      ..write(obj.endDate)
      ..writeByte(4)
      ..write(obj.taskIds)
      ..writeByte(5)
      ..write(obj.calendarEventIds)
      ..writeByte(6)
      ..write(obj.age)
      ..writeByte(7)
      ..write(obj.budget)
      ..writeByte(8)
      ..write(obj.experience)
      ..writeByte(9)
      ..write(obj.timePercentage)
      ..writeByte(10)
      ..write(obj.intensity);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlanAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
