// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'player_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PlayerModelAdapter extends TypeAdapter<PlayerModel> {
  @override
  final int typeId = 0;

  @override
  PlayerModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PlayerModel(
      id: fields[0] as String,
      name: fields[1] as String,
      level: fields[2] as int,
      xp: fields[3] as double,
      dna: fields[4] as int,
      coins: fields[5] as int,
      equippedSkinId: fields[6] as String,
      ownedSkinIds: (fields[7] as List).cast<String>(),
      leaguePoints: fields[8] as int,
      loginStreak: fields[9] as int,
      lastLoginDate: fields[10] as DateTime,
      stats: (fields[11] as Map).cast<String, int>(),
    );
  }

  @override
  void write(BinaryWriter writer, PlayerModel obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.level)
      ..writeByte(3)
      ..write(obj.xp)
      ..writeByte(4)
      ..write(obj.dna)
      ..writeByte(5)
      ..write(obj.coins)
      ..writeByte(6)
      ..write(obj.equippedSkinId)
      ..writeByte(7)
      ..write(obj.ownedSkinIds)
      ..writeByte(8)
      ..write(obj.leaguePoints)
      ..writeByte(9)
      ..write(obj.loginStreak)
      ..writeByte(10)
      ..write(obj.lastLoginDate)
      ..writeByte(11)
      ..write(obj.stats);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlayerModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
