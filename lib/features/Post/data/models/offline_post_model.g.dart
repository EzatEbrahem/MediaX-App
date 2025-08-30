// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'offline_post_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class OfflinePostModelAdapter extends TypeAdapter<OfflinePostModel> {
  @override
  final int typeId = 5;

  @override
  OfflinePostModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return OfflinePostModel(
      user: fields[7] as UserDataModel?,
      id: fields[0] as String,
      content: fields[2] as String?,
      userId: fields[1] as String,
      likesCount: fields[5] as int,
      commentsCount: fields[6] as int,
      imageUrl: fields[3] as String?,
      createdAt: fields[4] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, OfflinePostModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.content)
      ..writeByte(3)
      ..write(obj.imageUrl)
      ..writeByte(4)
      ..write(obj.createdAt)
      ..writeByte(5)
      ..write(obj.likesCount)
      ..writeByte(6)
      ..write(obj.commentsCount)
      ..writeByte(7)
      ..write(obj.user);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OfflinePostModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
