// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'university.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UniversityAdapter extends TypeAdapter<University> {
  @override
  final int typeId = 1;

  @override
  University read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return University(
      id: fields[0] as String,
      name: fields[1] as String,
      location: fields[2] as String,
      website: fields[3] as String?,
      imageUrl: fields[4] as String?,
      createdAt: fields[5] as DateTime?,
      updatedAt: fields[6] as DateTime?,
      isFavorite: fields[7] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, University obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.location)
      ..writeByte(3)
      ..write(obj.website)
      ..writeByte(4)
      ..write(obj.imageUrl)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.updatedAt)
      ..writeByte(7)
      ..write(obj.isFavorite);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UniversityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
