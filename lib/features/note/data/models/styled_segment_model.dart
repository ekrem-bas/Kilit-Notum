import 'package:kilit_not/core/constants/editor_constants.dart';
import 'package:kilit_not/features/note/domain/entities/styled_segment_entity.dart';

/// `StyledSegmentEntity` için JSON serileştirme modeli.
class StyledSegmentModel extends StyledSegmentEntity {
  const StyledSegmentModel({
    required super.text,
    super.style,
  });

  factory StyledSegmentModel.fromEntity(StyledSegmentEntity entity) {
    return StyledSegmentModel(
      text: entity.text,
      style: entity.style,
    );
  }

  factory StyledSegmentModel.fromJson(Map<String, dynamic> json) {
    final rawFontSize = json['fontSize'];
    final parsedFontSize = rawFontSize is num
        ? rawFontSize
            .toDouble()
            .clamp(EditorConstants.minFontSize, EditorConstants.maxFontSize)
            .toDouble()
        : null;

    return StyledSegmentModel(
      text: json['text'] is String ? json['text'] as String : '',
      style: SegmentStyle(
        isBold: json['isBold'] is bool ? json['isBold'] as bool : false,
        isItalic: json['isItalic'] is bool ? json['isItalic'] as bool : false,
        isUnderline:
            json['isUnderline'] is bool ? json['isUnderline'] as bool : false,
        isStrikethrough: json['isStrikethrough'] is bool
            ? json['isStrikethrough'] as bool
            : false,
        inkColor: NoteInkColor.fromStorageKey(json['inkColor'] as String?),
        highlightColor: NoteHighlightColor.fromStorageKey(
          json['highlightColor'] as String?,
        ),
        fontSize: parsedFontSize,
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        'text': text,
        'isBold': style.isBold,
        'isItalic': style.isItalic,
        'isUnderline': style.isUnderline,
        'isStrikethrough': style.isStrikethrough,
        'inkColor': style.inkColor.storageKey,
        'highlightColor': style.highlightColor.storageKey,
        if (style.fontSize != null) 'fontSize': style.fontSize,
      };
}
