// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'datable_event.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DatableEventAdapter extends TypeAdapter<DatableEvent> {
  @override
  final int typeId = 0;

  @override
  DatableEvent read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DatableEvent(
      id: fields[0] as String,
      title: fields[1] as String,
      startTime: fields[2] as DateTime,
      endTime: fields[3] as DateTime,
      content: fields[4] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, DatableEvent obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.startTime)
      ..writeByte(3)
      ..write(obj.endTime)
      ..writeByte(4)
      ..write(obj.content);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DatableEventAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
