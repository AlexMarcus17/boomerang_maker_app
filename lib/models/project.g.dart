// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PositionAdapter extends TypeAdapter<Position> {
  @override
  final int typeId = 3;

  @override
  Position read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Position(
      x: fields[0] as double,
      y: fields[1] as double,
    );
  }

  @override
  void write(BinaryWriter writer, Position obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.x)
      ..writeByte(1)
      ..write(obj.y);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PositionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class SizeAdapter extends TypeAdapter<Size> {
  @override
  final int typeId = 4;

  @override
  Size read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Size(
      width: fields[0] as double,
      height: fields[1] as double,
    );
  }

  @override
  void write(BinaryWriter writer, Size obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.width)
      ..writeByte(1)
      ..write(obj.height);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SizeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ProjectTextItemAdapter extends TypeAdapter<ProjectTextItem> {
  @override
  final int typeId = 5;

  @override
  ProjectTextItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ProjectTextItem(
      id: fields[0] as String,
      text: fields[1] as String,
      position: fields[2] as Position,
      rotation: fields[3] as double,
      colorValue: fields[4] as int,
      fontSize: fields[5] as double,
      fontWeight: fields[6] as int,
      fontFamily: fields[7] as String,
      textAlign: fields[8] as int,
    );
  }

  @override
  void write(BinaryWriter writer, ProjectTextItem obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.text)
      ..writeByte(2)
      ..write(obj.position)
      ..writeByte(3)
      ..write(obj.rotation)
      ..writeByte(4)
      ..write(obj.colorValue)
      ..writeByte(5)
      ..write(obj.fontSize)
      ..writeByte(6)
      ..write(obj.fontWeight)
      ..writeByte(7)
      ..write(obj.fontFamily)
      ..writeByte(8)
      ..write(obj.textAlign);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProjectTextItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ProjectStickerItemAdapter extends TypeAdapter<ProjectStickerItem> {
  @override
  final int typeId = 6;

  @override
  ProjectStickerItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ProjectStickerItem(
      id: fields[0] as String,
      imagePath: fields[1] as String,
      position: fields[2] as Position,
      rotation: fields[3] as double,
      scale: fields[4] as double,
      isCustom: fields[5] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, ProjectStickerItem obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.imagePath)
      ..writeByte(2)
      ..write(obj.position)
      ..writeByte(3)
      ..write(obj.rotation)
      ..writeByte(4)
      ..write(obj.scale)
      ..writeByte(5)
      ..write(obj.isCustom);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProjectStickerItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ProjectMusicAdapter extends TypeAdapter<ProjectMusic> {
  @override
  final int typeId = 7;

  @override
  ProjectMusic read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ProjectMusic(
      filePath: fields[0] as String,
      startTimeMilliseconds: fields[1] as int,
    );
  }

  @override
  void write(BinaryWriter writer, ProjectMusic obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.filePath)
      ..writeByte(1)
      ..write(obj.startTimeMilliseconds);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProjectMusicAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ProjectAdapter extends TypeAdapter<Project> {
  @override
  final int typeId = 8;

  @override
  Project read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Project(
      id: fields[0] as String,
      name: fields[1] as String,
      videoPath: fields[2] as String,
      loopType: fields[3] as LoopType,
      loopTimes: fields[4] as int,
      loopSpeed: fields[5] as double,
      overlay: fields[6] as OverlayType,
      texts: (fields[7] as List).cast<ProjectTextItem>(),
      stickers: (fields[8] as List).cast<ProjectStickerItem>(),
      music: fields[9] as ProjectMusic?,
      reversedVideoPath: fields[10] as String,
      boomerangVideoPath: fields[11] as String,
      pingpongVideoPath: fields[12] as String,
      createdAt: fields[13] as DateTime,
      updatedAt: fields[14] as DateTime,
      thumbnailPath: fields[15] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Project obj) {
    writer
      ..writeByte(17)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.videoPath)
      ..writeByte(3)
      ..write(obj.loopType)
      ..writeByte(4)
      ..write(obj.loopTimes)
      ..writeByte(5)
      ..write(obj.loopSpeed)
      ..writeByte(6)
      ..write(obj.overlay)
      ..writeByte(7)
      ..write(obj.texts)
      ..writeByte(8)
      ..write(obj.stickers)
      ..writeByte(9)
      ..write(obj.music)
      ..writeByte(10)
      ..write(obj.reversedVideoPath)
      ..writeByte(11)
      ..write(obj.boomerangVideoPath)
      ..writeByte(12)
      ..write(obj.pingpongVideoPath)
      ..writeByte(13)
      ..write(obj.createdAt)
      ..writeByte(14)
      ..write(obj.updatedAt)
      ..writeByte(15)
      ..write(obj.thumbnailPath);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProjectAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class FontTypeAdapter extends TypeAdapter<FontType> {
  @override
  final int typeId = 0;

  @override
  FontType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return FontType.defaultfont;
      case 1:
        return FontType.brush;
      case 2:
        return FontType.bubble;
      case 3:
        return FontType.cacao;
      case 4:
        return FontType.caramel;
      case 5:
        return FontType.carnival;
      case 6:
        return FontType.cartoon;
      case 7:
        return FontType.cereal;
      case 8:
        return FontType.cheese;
      case 9:
        return FontType.chips;
      case 10:
        return FontType.corn;
      case 11:
        return FontType.dessert;
      case 12:
        return FontType.garden;
      case 13:
        return FontType.giggle;
      case 14:
        return FontType.glue;
      case 15:
        return FontType.jelly;
      case 16:
        return FontType.lobster;
      case 17:
        return FontType.magical;
      case 18:
        return FontType.milk;
      case 19:
        return FontType.morning;
      case 20:
        return FontType.pancake;
      case 21:
        return FontType.peace;
      case 22:
        return FontType.playball;
      case 23:
        return FontType.shiny;
      case 24:
        return FontType.stone;
      case 25:
        return FontType.trivia;
      case 26:
        return FontType.water;
      default:
        return FontType.defaultfont;
    }
  }

  @override
  void write(BinaryWriter writer, FontType obj) {
    switch (obj) {
      case FontType.defaultfont:
        writer.writeByte(0);
        break;
      case FontType.brush:
        writer.writeByte(1);
        break;
      case FontType.bubble:
        writer.writeByte(2);
        break;
      case FontType.cacao:
        writer.writeByte(3);
        break;
      case FontType.caramel:
        writer.writeByte(4);
        break;
      case FontType.carnival:
        writer.writeByte(5);
        break;
      case FontType.cartoon:
        writer.writeByte(6);
        break;
      case FontType.cereal:
        writer.writeByte(7);
        break;
      case FontType.cheese:
        writer.writeByte(8);
        break;
      case FontType.chips:
        writer.writeByte(9);
        break;
      case FontType.corn:
        writer.writeByte(10);
        break;
      case FontType.dessert:
        writer.writeByte(11);
        break;
      case FontType.garden:
        writer.writeByte(12);
        break;
      case FontType.giggle:
        writer.writeByte(13);
        break;
      case FontType.glue:
        writer.writeByte(14);
        break;
      case FontType.jelly:
        writer.writeByte(15);
        break;
      case FontType.lobster:
        writer.writeByte(16);
        break;
      case FontType.magical:
        writer.writeByte(17);
        break;
      case FontType.milk:
        writer.writeByte(18);
        break;
      case FontType.morning:
        writer.writeByte(19);
        break;
      case FontType.pancake:
        writer.writeByte(20);
        break;
      case FontType.peace:
        writer.writeByte(21);
        break;
      case FontType.playball:
        writer.writeByte(22);
        break;
      case FontType.shiny:
        writer.writeByte(23);
        break;
      case FontType.stone:
        writer.writeByte(24);
        break;
      case FontType.trivia:
        writer.writeByte(25);
        break;
      case FontType.water:
        writer.writeByte(26);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FontTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class LoopTypeAdapter extends TypeAdapter<LoopType> {
  @override
  final int typeId = 1;

  @override
  LoopType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return LoopType.boomerang;
      case 1:
        return LoopType.forward;
      case 2:
        return LoopType.backward;
      case 3:
        return LoopType.pingpong;
      default:
        return LoopType.boomerang;
    }
  }

  @override
  void write(BinaryWriter writer, LoopType obj) {
    switch (obj) {
      case LoopType.boomerang:
        writer.writeByte(0);
        break;
      case LoopType.forward:
        writer.writeByte(1);
        break;
      case LoopType.backward:
        writer.writeByte(2);
        break;
      case LoopType.pingpong:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LoopTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class OverlayTypeAdapter extends TypeAdapter<OverlayType> {
  @override
  final int typeId = 2;

  @override
  OverlayType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return OverlayType.none;
      case 1:
        return OverlayType.stars;
      case 2:
        return OverlayType.vintage;
      case 3:
        return OverlayType.sparkle;
      case 4:
        return OverlayType.rain;
      case 5:
        return OverlayType.hearts;
      case 6:
        return OverlayType.glitch;
      case 7:
        return OverlayType.snow;
      case 8:
        return OverlayType.film;
      default:
        return OverlayType.none;
    }
  }

  @override
  void write(BinaryWriter writer, OverlayType obj) {
    switch (obj) {
      case OverlayType.none:
        writer.writeByte(0);
        break;
      case OverlayType.stars:
        writer.writeByte(1);
        break;
      case OverlayType.vintage:
        writer.writeByte(2);
        break;
      case OverlayType.sparkle:
        writer.writeByte(3);
        break;
      case OverlayType.rain:
        writer.writeByte(4);
        break;
      case OverlayType.hearts:
        writer.writeByte(5);
        break;
      case OverlayType.glitch:
        writer.writeByte(6);
        break;
      case OverlayType.snow:
        writer.writeByte(7);
        break;
      case OverlayType.film:
        writer.writeByte(8);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OverlayTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
