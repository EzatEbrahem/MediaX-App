// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tag_search_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TagSearchModelAdapter extends TypeAdapter<TagSearchModel> {
  @override
  final int typeId = 2;

  @override
  TagSearchModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TagSearchModel(
      id: fields[0] as String,
      name: fields[1] as String,
      postsId: (fields[2] as List).cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, TagSearchModel obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.postsId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TagSearchModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
