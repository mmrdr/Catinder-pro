// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favorite_cat.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FavoriteCatAdapter extends TypeAdapter<FavoriteCat> {
  @override
  final int typeId = 0;

  @override
  FavoriteCat read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FavoriteCat()
      ..imageId = fields[0] as String
      ..url = fields[1] as String
      ..name = fields[2] as String?
      ..createdAt = fields[3] as DateTime;
  }

  @override
  void write(BinaryWriter writer, FavoriteCat obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.imageId)
      ..writeByte(1)
      ..write(obj.url)
      ..writeByte(2)
      ..write(obj.name)
      ..writeByte(3)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FavoriteCatAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
