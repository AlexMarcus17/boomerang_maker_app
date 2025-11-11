import 'package:flutter/material.dart';
import 'package:videolooper/models/project.dart';
import 'package:videolooper/widgets/draggable_text.dart';
import 'package:videolooper/widgets/draggable_sticker.dart';

class ModelConverters {
  // Convert TextItem to ProjectTextItem for database storage
  static ProjectTextItem textItemToProjectTextItem(TextItem textItem) {
    final fontWeightIndex =
        _fontWeightToIndex(textItem.style.fontWeight ?? FontWeight.normal);
    final textAlignIndex = _textAlignToIndex(textItem.textAlign);

    return ProjectTextItem(
      id: textItem.id!, // ID should always exist now
      text: textItem.text,
      position: Position.fromOffset(textItem.position),
      rotation: textItem.rotation,
      colorValue: textItem.style.color?.value ?? Colors.white.value,
      fontSize: textItem.style.fontSize ?? 24.0,
      fontWeight: fontWeightIndex,
      fontFamily: textItem.style.fontFamily ?? 'Default',
      textAlign: textAlignIndex,
    );
  }

  // Convert ProjectTextItem to TextItem for editor use
  static TextItem projectTextItemToTextItem(ProjectTextItem projectTextItem) {
    final fontWeight = _indexToFontWeight(projectTextItem.fontWeight);
    final textAlign = _indexToTextAlign(projectTextItem.textAlign);

    return TextItem(
      id: projectTextItem.id, // Preserve the ID
      text: projectTextItem.text,
      position: projectTextItem.position.toOffset(),
      rotation: projectTextItem.rotation,
      style: TextStyle(
        color: Color(projectTextItem.colorValue),
        fontSize: projectTextItem.fontSize,
        fontWeight: fontWeight,
        fontFamily: projectTextItem.fontFamily == 'Default'
            ? null
            : projectTextItem.fontFamily,
        shadows: const [
          Shadow(
            offset: Offset(1, 1),
            blurRadius: 3,
            color: Colors.black,
          ),
        ],
      ),
      textAlign: textAlign,
    );
  }

  // Convert StickerItem to ProjectStickerItem for database storage
  static ProjectStickerItem stickerItemToProjectStickerItem(
      StickerItem stickerItem) {
    return ProjectStickerItem(
      id: stickerItem.id!, // ID should always exist now
      imagePath: stickerItem.imagePath,
      position: Position.fromOffset(stickerItem.position),
      rotation: stickerItem.rotation,
      scale: stickerItem.scale,
      isCustom: stickerItem.isCustom,
    );
  }

  // Convert ProjectStickerItem to StickerItem for editor use
  static StickerItem projectStickerItemToStickerItem(
      ProjectStickerItem projectStickerItem) {
    return StickerItem(
      id: projectStickerItem.id, // Preserve the ID
      imagePath: projectStickerItem.imagePath,
      position: projectStickerItem.position.toOffset(),
      rotation: projectStickerItem.rotation,
      scale: projectStickerItem.scale,
      isCustom: projectStickerItem.isCustom,
    );
  }

  // Helper methods for FontWeight conversion
  static int _fontWeightToIndex(FontWeight fontWeight) {
    const weights = [
      FontWeight.w100,
      FontWeight.w200,
      FontWeight.w300,
      FontWeight.w400,
      FontWeight.w500,
      FontWeight.w600,
      FontWeight.w700,
      FontWeight.w800,
      FontWeight.w900,
    ];
    return weights.indexOf(fontWeight);
  }

  static FontWeight _indexToFontWeight(int index) {
    const weights = [
      FontWeight.w100,
      FontWeight.w200,
      FontWeight.w300,
      FontWeight.w400,
      FontWeight.w500,
      FontWeight.w600,
      FontWeight.w700,
      FontWeight.w800,
      FontWeight.w900,
    ];
    if (index >= 0 && index < weights.length) {
      return weights[index];
    }
    return FontWeight.normal;
  }

  // Helper methods for TextAlign conversion
  static int _textAlignToIndex(TextAlign textAlign) {
    const aligns = [
      TextAlign.left,
      TextAlign.right,
      TextAlign.center,
      TextAlign.justify,
      TextAlign.start,
      TextAlign.end,
    ];
    return aligns.indexOf(textAlign);
  }

  static TextAlign _indexToTextAlign(int index) {
    const aligns = [
      TextAlign.left,
      TextAlign.right,
      TextAlign.center,
      TextAlign.justify,
      TextAlign.start,
      TextAlign.end,
    ];
    if (index >= 0 && index < aligns.length) {
      return aligns[index];
    }
    return TextAlign.center;
  }

  // Convert a list of TextItems to ProjectTextItems
  static List<ProjectTextItem> textItemsToProjectTextItems(
      List<TextItem> textItems) {
    return textItems.map((item) => textItemToProjectTextItem(item)).toList();
  }

  // Convert a list of ProjectTextItems to TextItems
  static List<TextItem> projectTextItemsToTextItems(
      List<ProjectTextItem> projectTextItems) {
    return projectTextItems
        .map((item) => projectTextItemToTextItem(item))
        .toList();
  }

  // Convert a list of StickerItems to ProjectStickerItems
  static List<ProjectStickerItem> stickerItemsToProjectStickerItems(
      List<StickerItem> stickerItems) {
    return stickerItems
        .map((item) => stickerItemToProjectStickerItem(item))
        .toList();
  }

  // Convert a list of ProjectStickerItems to StickerItems
  static List<StickerItem> projectStickerItemsToStickerItems(
      List<ProjectStickerItem> projectStickerItems) {
    return projectStickerItems
        .map((item) => projectStickerItemToStickerItem(item))
        .toList();
  }
}
