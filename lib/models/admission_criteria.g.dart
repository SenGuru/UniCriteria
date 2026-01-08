// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admission_criteria.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AdmissionCriteriaAdapter extends TypeAdapter<AdmissionCriteria> {
  @override
  final int typeId = 0;

  @override
  AdmissionCriteria read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AdmissionCriteria(
      id: fields[0] as String,
      universityId: fields[1] as String,
      name: fields[2] as String,
      value: fields[3] as String,
      weight: fields[4] as double,
      sourceUrl: fields[5] as String?,
      isRequired: fields[6] as bool,
      note: fields[7] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, AdmissionCriteria obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.universityId)
      ..writeByte(2)
      ..write(obj.name)
      ..writeByte(3)
      ..write(obj.value)
      ..writeByte(4)
      ..write(obj.weight)
      ..writeByte(5)
      ..write(obj.sourceUrl)
      ..writeByte(6)
      ..write(obj.isRequired)
      ..writeByte(7)
      ..write(obj.note);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdmissionCriteriaAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
