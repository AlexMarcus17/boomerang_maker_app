import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

part 'project.g.dart';

// Enums for project properties

@HiveType(typeId: 0)
enum FontType {
  @HiveField(0)
  defaultfont,
  @HiveField(1)
  brush,
  @HiveField(2)
  bubble,
  @HiveField(3)
  cacao,
  @HiveField(4)
  caramel,
  @HiveField(5)
  carnival,
  @HiveField(6)
  cartoon,
  @HiveField(7)
  cereal,
  @HiveField(8)
  cheese,
  @HiveField(9)
  chips,
  @HiveField(10)
  corn,
  @HiveField(11)
  dessert,
  @HiveField(12)
  garden,
  @HiveField(13)
  giggle,
  @HiveField(14)
  glue,
  @HiveField(15)
  jelly,
  @HiveField(16)
  lobster,
  @HiveField(17)
  magical,
  @HiveField(18)
  milk,
  @HiveField(19)
  morning,
  @HiveField(20)
  pancake,
  @HiveField(21)
  peace,
  @HiveField(22)
  playball,
  @HiveField(23)
  shiny,
  @HiveField(24)
  stone,
  @HiveField(25)
  trivia,
  @HiveField(26)
  water,
}

const List<String> stickerPaths = [
  'assets/card.png',
  'assets/card.png',
  'assets/card.png',
  'assets/card.png',
  'assets/card.png',
  'assets/card.png',
  'assets/card.png',
  'assets/card.png',
  'assets/card.png',
  'assets/card.png',
  'assets/card.png',
  'assets/card.png',
  'assets/card.png',
  'assets/card.png',
  'assets/card.png',
  'assets/card.png',
  'assets/card.png',
  'assets/card.png',
  'assets/card.png',
  'assets/card.png',
  'assets/card.png',
  'assets/card.png',
  'assets/card.png',
  'assets/card.png',
  'assets/card.png',
  'assets/card.png',
  'assets/card.png',
  'assets/card.png',
];

const List<String> fontNames = [
  'Default',
  'Brush',
  'Bubble',
  'Cacao',
  'Caramel',
  'Carnival',
  'Cartoon',
  'Cereal',
  'Cheese',
  'Chips',
  'Corn',
  'Dessert',
  'Garden',
  'Giggle',
  'Glue',
  'Jelly',
  'Lobster',
  'Magical',
  'Milk',
  'Morning',
  'Pancake',
  'Peace',
  'Playball',
  'Shiny',
  'Stone',
  'Trivia',
  'Water',
];

class FontHelper {
  static String getFontName(FontType fontType) {
    switch (fontType) {
      case FontType.defaultfont:
        return 'Default';
      case FontType.brush:
        return 'Brush';
      case FontType.bubble:
        return 'Bubble';
      case FontType.cacao:
        return 'Cacao';
      case FontType.caramel:
        return 'Caramel';
      case FontType.carnival:
        return 'Carnival';
      case FontType.cartoon:
        return 'Cartoon';
      case FontType.cereal:
        return 'Cereal';
      case FontType.cheese:
        return 'Cheese';
      case FontType.chips:
        return 'Chips';
      case FontType.corn:
        return 'Corn';
      case FontType.dessert:
        return 'Dessert';
      case FontType.garden:
        return 'Garden';
      case FontType.giggle:
        return 'Giggle';
      case FontType.glue:
        return 'Glue';
      case FontType.jelly:
        return 'Jelly';
      case FontType.lobster:
        return 'Lobster';
      case FontType.magical:
        return 'Magical';
      case FontType.milk:
        return 'Milk';
      case FontType.morning:
        return 'Morning';
      case FontType.pancake:
        return 'Pancake';
      case FontType.peace:
        return 'Peace';
      case FontType.playball:
        return 'Playball';
      case FontType.shiny:
        return 'Shiny';

      case FontType.stone:
        return 'Stone';
      case FontType.trivia:
        return 'Trivia';
      case FontType.water:
        return 'Water';
    }
  }
}

@HiveType(typeId: 1)
enum LoopType {
  @HiveField(0)
  boomerang,
  @HiveField(1)
  forward,
  @HiveField(2)
  backward,
  @HiveField(3)
  pingpong,
}

@HiveType(typeId: 2)
enum OverlayType {
  @HiveField(0)
  none,
  @HiveField(1)
  stars,
  @HiveField(2)
  vintage,
  @HiveField(3)
  sparkle,
  @HiveField(4)
  rain,
  @HiveField(5)
  hearts,
  @HiveField(6)
  glitch,
  @HiveField(7)
  snow,
  @HiveField(8)
  film,
}

// Hive-compatible position class
@HiveType(typeId: 3)
class Position {
  @HiveField(0)
  final double x;
  @HiveField(1)
  final double y;

  const Position({
    required this.x,
    required this.y,
  });

  Position copyWith({
    double? x,
    double? y,
  }) {
    return Position(
      x: x ?? this.x,
      y: y ?? this.y,
    );
  }

  // Convert to Flutter Offset
  Offset toOffset() => Offset(x, y);

  // Create from Flutter Offset
  Position.fromOffset(Offset offset)
      : x = offset.dx,
        y = offset.dy;

  Map<String, dynamic> toJson() {
    return {
      'x': x,
      'y': y,
    };
  }

  factory Position.fromJson(Map<String, dynamic> json) {
    return Position(
      x: json['x']?.toDouble() ?? 0.0,
      y: json['y']?.toDouble() ?? 0.0,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Position && other.x == x && other.y == y;
  }

  @override
  int get hashCode => x.hashCode ^ y.hashCode;

  @override
  String toString() => 'Position(x: $x, y: $y)';
}

// Hive-compatible size class
@HiveType(typeId: 4)
class Size {
  @HiveField(0)
  final double width;
  @HiveField(1)
  final double height;

  const Size({
    required this.width,
    required this.height,
  });

  Size copyWith({
    double? width,
    double? height,
  }) {
    return Size(
      width: width ?? this.width,
      height: height ?? this.height,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'width': width,
      'height': height,
    };
  }

  factory Size.fromJson(Map<String, dynamic> json) {
    return Size(
      width: json['width']?.toDouble() ?? 0.0,
      height: json['height']?.toDouble() ?? 0.0,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Size && other.width == width && other.height == height;
  }

  @override
  int get hashCode => width.hashCode ^ height.hashCode;

  @override
  String toString() => 'Size(width: $width, height: $height)';
}

// Project text item (serializable version of TextItem)
@HiveType(typeId: 5)
class ProjectTextItem {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String text;
  @HiveField(2)
  final Position position;
  @HiveField(3)
  final double rotation;
  @HiveField(4)
  final int colorValue;
  @HiveField(5)
  final double fontSize;
  @HiveField(6)
  final int fontWeight; // index of FontWeight
  @HiveField(7)
  final String fontFamily;
  @HiveField(8)
  final int textAlign; // index of TextAlign

  const ProjectTextItem({
    required this.id,
    required this.text,
    required this.position,
    this.rotation = 0.0,
    required this.colorValue,
    required this.fontSize,
    required this.fontWeight,
    required this.fontFamily,
    required this.textAlign,
  });

  ProjectTextItem copyWith({
    String? id,
    String? text,
    Position? position,
    double? rotation,
    int? colorValue,
    double? fontSize,
    int? fontWeight,
    String? fontFamily,
    int? textAlign,
  }) {
    return ProjectTextItem(
      id: id ?? this.id,
      text: text ?? this.text,
      position: position ?? this.position,
      rotation: rotation ?? this.rotation,
      colorValue: colorValue ?? this.colorValue,
      fontSize: fontSize ?? this.fontSize,
      fontWeight: fontWeight ?? this.fontWeight,
      fontFamily: fontFamily ?? this.fontFamily,
      textAlign: textAlign ?? this.textAlign,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProjectTextItem &&
        other.id == id &&
        other.text == text &&
        other.position == position &&
        other.rotation == rotation &&
        other.colorValue == colorValue &&
        other.fontSize == fontSize &&
        other.fontWeight == fontWeight &&
        other.fontFamily == fontFamily &&
        other.textAlign == textAlign;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        text.hashCode ^
        position.hashCode ^
        rotation.hashCode ^
        colorValue.hashCode ^
        fontSize.hashCode ^
        fontWeight.hashCode ^
        fontFamily.hashCode ^
        textAlign.hashCode;
  }

  @override
  String toString() => 'ProjectTextItem(id: $id, text: $text)';
}

// Project sticker item (serializable version of StickerItem)
@HiveType(typeId: 6)
class ProjectStickerItem {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String imagePath;
  @HiveField(2)
  final Position position;
  @HiveField(3)
  final double rotation;
  @HiveField(4)
  final double scale;
  @HiveField(5)
  final bool isCustom;

  const ProjectStickerItem({
    required this.id,
    required this.imagePath,
    required this.position,
    this.rotation = 0.0,
    this.scale = 1.0,
    this.isCustom = false,
  });

  ProjectStickerItem copyWith({
    String? id,
    String? imagePath,
    Position? position,
    double? rotation,
    double? scale,
    bool? isCustom,
  }) {
    return ProjectStickerItem(
      id: id ?? this.id,
      imagePath: imagePath ?? this.imagePath,
      position: position ?? this.position,
      rotation: rotation ?? this.rotation,
      scale: scale ?? this.scale,
      isCustom: isCustom ?? this.isCustom,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProjectStickerItem &&
        other.id == id &&
        other.imagePath == imagePath &&
        other.position == position &&
        other.rotation == rotation &&
        other.scale == scale &&
        other.isCustom == isCustom;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        imagePath.hashCode ^
        position.hashCode ^
        rotation.hashCode ^
        scale.hashCode ^
        isCustom.hashCode;
  }

  @override
  String toString() => 'ProjectStickerItem(id: $id, imagePath: $imagePath)';
}

// Music class
@HiveType(typeId: 7)
class ProjectMusic {
  @HiveField(0)
  final String filePath;
  @HiveField(1)
  final int startTimeMilliseconds;

  const ProjectMusic({
    required this.filePath,
    required this.startTimeMilliseconds,
  });

  ProjectMusic copyWith({
    String? filePath,
    int? startTimeMilliseconds,
  }) {
    return ProjectMusic(
      filePath: filePath ?? this.filePath,
      startTimeMilliseconds:
          startTimeMilliseconds ?? this.startTimeMilliseconds,
    );
  }

  Duration get startTime => Duration(milliseconds: startTimeMilliseconds);

  Map<String, dynamic> toJson() {
    return {
      'filePath': filePath,
      'startTime': startTimeMilliseconds,
    };
  }

  factory ProjectMusic.fromJson(Map<String, dynamic> json) {
    return ProjectMusic(
      filePath: json['filePath'] ?? '',
      startTimeMilliseconds: json['startTime'] ?? 0,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProjectMusic &&
        other.filePath == filePath &&
        other.startTimeMilliseconds == startTimeMilliseconds;
  }

  @override
  int get hashCode => filePath.hashCode ^ startTimeMilliseconds.hashCode;

  @override
  String toString() =>
      'ProjectMusic(filePath: $filePath, startTime: ${startTime})';
}

// Main Project class
@HiveType(typeId: 8)
class Project {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String videoPath;
  @HiveField(3)
  final LoopType loopType;
  @HiveField(4)
  final int loopTimes;
  @HiveField(5)
  final double loopSpeed;
  @HiveField(6)
  OverlayType overlay;
  @HiveField(7)
  final List<ProjectTextItem> texts;
  @HiveField(8)
  final List<ProjectStickerItem> stickers;
  @HiveField(9)
  final ProjectMusic? music;
  @HiveField(10)
  final String reversedVideoPath;
  @HiveField(11)
  final String boomerangVideoPath;
  @HiveField(12)
  final String pingpongVideoPath;
  @HiveField(13)
  final DateTime createdAt;
  @HiveField(14)
  final DateTime updatedAt;
  @HiveField(15)
  final String? thumbnailPath;

  // Available loop speeds
  static const List<double> availableLoopSpeeds = [
    0.25,
    0.5,
    0.75,
    1.0,
    1.5,
    2.0,
    2.5,
    3.0
  ];

  Project({
    required this.id,
    required this.name,
    required this.videoPath,
    this.loopType = LoopType.boomerang,
    this.loopTimes = 3,
    this.loopSpeed = 1.0,
    this.overlay = OverlayType.none,
    this.texts = const [],
    this.stickers = const [],
    this.music,
    required this.reversedVideoPath,
    required this.boomerangVideoPath,
    required this.pingpongVideoPath,
    required this.createdAt,
    required this.updatedAt,
    this.thumbnailPath,
  });

  Project copyWith({
    String? id,
    String? name,
    String? videoPath,
    LoopType? loopType,
    int? loopTimes,
    double? loopSpeed,
    OverlayType? overlay,
    List<ProjectTextItem>? texts,
    List<ProjectStickerItem>? stickers,
    ProjectMusic? music,
    String? reversedVideoPath,
    String? boomerangVideoPath,
    String? pingpongVideoPath,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? thumbnailPath,
  }) {
    return Project(
      id: id ?? this.id,
      name: name ?? this.name,
      videoPath: videoPath ?? this.videoPath,
      loopType: loopType ?? this.loopType,
      loopTimes: loopTimes ?? this.loopTimes,
      loopSpeed: loopSpeed ?? this.loopSpeed,
      overlay: overlay ?? this.overlay,
      texts: texts ?? this.texts,
      stickers: stickers ?? this.stickers,
      music: music ?? this.music,
      reversedVideoPath: reversedVideoPath ?? this.reversedVideoPath,
      boomerangVideoPath: boomerangVideoPath ?? this.boomerangVideoPath,
      pingpongVideoPath: pingpongVideoPath ?? this.pingpongVideoPath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
    );
  }

  // Add a sticker to the project
  Project addSticker(ProjectStickerItem sticker) {
    return copyWith(
      stickers: [...stickers, sticker],
      updatedAt: DateTime.now(),
    );
  }

  // Remove a sticker from the project
  Project removeSticker(String stickerId) {
    return copyWith(
      stickers: stickers.where((s) => s.id != stickerId).toList(),
      updatedAt: DateTime.now(),
    );
  }

  // Update a sticker in the project
  Project updateSticker(ProjectStickerItem updatedSticker) {
    return copyWith(
      stickers: stickers
          .map((s) => s.id == updatedSticker.id ? updatedSticker : s)
          .toList(),
      updatedAt: DateTime.now(),
    );
  }

  // Add text to the project
  Project addText(ProjectTextItem text) {
    return copyWith(
      texts: [...texts, text],
      updatedAt: DateTime.now(),
    );
  }

  // Remove text from the project
  Project removeText(String textId) {
    return copyWith(
      texts: texts.where((t) => t.id != textId).toList(),
      updatedAt: DateTime.now(),
    );
  }

  // Update text in the project
  Project updateText(ProjectTextItem updatedText) {
    return copyWith(
      texts:
          texts.map((t) => t.id == updatedText.id ? updatedText : t).toList(),
      updatedAt: DateTime.now(),
    );
  }

  // Get overlay path based on overlay type
  String get overlayPath {
    switch (overlay) {
      case OverlayType.none:
        return '';
      case OverlayType.film:
        return 'assets/overlays/film.png';
      case OverlayType.vintage:
        return 'assets/overlays/vintage.png';
      case OverlayType.glitch:
        return 'assets/overlays/glitch.png';
      case OverlayType.sparkle:
        return 'assets/overlays/sparkle.png';
      case OverlayType.rain:
        return 'assets/overlays/rain.png';
      case OverlayType.snow:
        return 'assets/overlays/snow.png';
      case OverlayType.hearts:
        return 'assets/overlays/hearts.png';
      case OverlayType.stars:
        return 'assets/overlays/stars.png';
    }
  }

  void changeOverlay(OverlayType newOverlay) {
    overlay = newOverlay;
  }

  static String overlayAvatarPath(OverlayType overlayType) {
    switch (overlayType) {
      case OverlayType.none:
        return 'assets/overlays2/none.png';
      case OverlayType.film:
        return 'assets/overlays2/film.png';
      case OverlayType.vintage:
        return 'assets/overlays2/vintage.png';
      case OverlayType.glitch:
        return 'assets/overlays2/glitch.png';
      case OverlayType.sparkle:
        return 'assets/overlays2/sparkle.png';
      case OverlayType.rain:
        return 'assets/overlays2/rain.png';
      case OverlayType.snow:
        return 'assets/overlays2/snow.png';
      case OverlayType.hearts:
        return 'assets/overlays2/hearts.png';
      case OverlayType.stars:
        return 'assets/overlays2/stars.png';
    }
  }

  static String overlayName(OverlayType overlayType) {
    switch (overlayType) {
      case OverlayType.none:
        return 'None';
      case OverlayType.film:
        return 'Film';
      case OverlayType.vintage:
        return 'Vintage';
      case OverlayType.glitch:
        return 'Glitch';
      case OverlayType.sparkle:
        return 'Sparkle';
      case OverlayType.rain:
        return 'Rain';
      case OverlayType.snow:
        return 'Snow';
      case OverlayType.hearts:
        return 'Hearts';
      case OverlayType.stars:
        return 'Stars';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'videoPath': videoPath,
      'loopType': loopType.index,
      'loopTimes': loopTimes,
      'loopSpeed': loopSpeed,
      'overlay': overlay.index,
      'texts': texts.map((t) => t.toString()).toList(),
      'stickers': stickers.map((s) => s.toString()).toList(),
      'music': music?.toJson(),
      'reversedVideoPath': reversedVideoPath,
      'boomerangVideoPath': boomerangVideoPath,
      'pingpongVideoPath': pingpongVideoPath,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      videoPath: json['videoPath'] ?? '',
      loopType: LoopType.values[json['loopType'] ?? 0],
      loopTimes: json['loopTimes'] ?? 3,
      loopSpeed: json['loopSpeed']?.toDouble() ?? 1.0,
      overlay: OverlayType.values[json['overlay'] ?? 0],
      texts: [], // Simplified for JSON, use Hive for full serialization
      stickers: [], // Simplified for JSON, use Hive for full serialization
      music:
          json['music'] != null ? ProjectMusic.fromJson(json['music']) : null,
      reversedVideoPath: json['reversedVideoPath'] ?? '',
      boomerangVideoPath: json['boomerangVideoPath'] ?? '',
      pingpongVideoPath: json['pingpongVideoPath'] ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt'] ?? '') ?? DateTime.now(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Project &&
        other.id == id &&
        other.name == name &&
        other.videoPath == videoPath &&
        other.loopType == loopType &&
        other.loopTimes == loopTimes &&
        other.loopSpeed == loopSpeed &&
        other.overlay == overlay &&
        listEquals(other.texts, texts) &&
        listEquals(other.stickers, stickers) &&
        other.music == music &&
        other.reversedVideoPath == reversedVideoPath &&
        other.boomerangVideoPath == boomerangVideoPath &&
        other.pingpongVideoPath == pingpongVideoPath;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        videoPath.hashCode ^
        loopType.hashCode ^
        loopTimes.hashCode ^
        loopSpeed.hashCode ^
        overlay.hashCode ^
        texts.hashCode ^
        stickers.hashCode ^
        music.hashCode ^
        reversedVideoPath.hashCode ^
        boomerangVideoPath.hashCode ^
        pingpongVideoPath.hashCode;
  }

  @override
  String toString() => 'Project(id: $id, name: $name)';
}

// Factory class for creating new projects
class ProjectFactory {
  static Project createNewProject({
    required String videoPath,
    String? name,
    required String reversedVideoPath,
    required String boomerangVideoPath,
    required String pingpongVideoPath,
    String? thumbnailPath,
  }) {
    final now = DateTime.now();
    final id = '${now.millisecondsSinceEpoch}';

    return Project(
      id: id,
      name: name ?? 'Boomerang ${now.day}/${now.month}/${now.year}',
      videoPath: videoPath,
      reversedVideoPath: reversedVideoPath,
      boomerangVideoPath: boomerangVideoPath,
      pingpongVideoPath: pingpongVideoPath,
      createdAt: now,
      updatedAt: now,
      thumbnailPath: thumbnailPath,
    );
  }
}

// Legacy support classes (to maintain compatibility with existing widgets)
class Sticker {
  final String name;
  final String path;

  const Sticker({
    required this.name,
    required this.path,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'path': path,
    };
  }

  factory Sticker.fromJson(Map<String, dynamic> json) {
    return Sticker(
      name: json['name'] ?? '',
      path: json['path'] ?? '',
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Sticker && other.name == name && other.path == path;
  }

  @override
  int get hashCode => name.hashCode ^ path.hashCode;

  @override
  String toString() => 'Sticker(name: $name, path: $path)';
}

class StickerCategory {
  final String name;
  final List<Sticker> stickers;

  const StickerCategory({
    required this.name,
    required this.stickers,
  });

  StickerCategory copyWith({
    String? name,
    List<Sticker>? stickers,
  }) {
    return StickerCategory(
      name: name ?? this.name,
      stickers: stickers ?? this.stickers,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'stickers': stickers.map((s) => s.toJson()).toList(),
    };
  }

  factory StickerCategory.fromJson(Map<String, dynamic> json) {
    return StickerCategory(
      name: json['name'] ?? '',
      stickers: (json['stickers'] as List?)
              ?.map((s) => Sticker.fromJson(s))
              .toList() ??
          [],
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StickerCategory &&
        other.name == name &&
        listEquals(other.stickers, stickers);
  }

  @override
  int get hashCode => name.hashCode ^ stickers.hashCode;

  @override
  String toString() =>
      'StickerCategory(name: $name, stickers: ${stickers.length})';
}

class Font {
  final String name;
  final String path;

  const Font({
    required this.name,
    required this.path,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'path': path,
    };
  }

  factory Font.fromJson(Map<String, dynamic> json) {
    return Font(
      name: json['name'] ?? '',
      path: json['path'] ?? '',
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Font && other.name == name && other.path == path;
  }

  @override
  int get hashCode => name.hashCode ^ path.hashCode;

  @override
  String toString() => 'Font(name: $name, path: $path)';
}
