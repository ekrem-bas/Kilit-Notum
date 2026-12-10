import 'package:equatable/equatable.dart';

/// Zengin metin segmentleri için tema duyarlı mürekkep renk tokenları.
enum NoteInkColor {
  defaultInk('default'),
  terracotta('terracotta'),
  forest('forest'),
  ocean('ocean');

  const NoteInkColor(this.storageKey);

  final String storageKey;

  static NoteInkColor fromStorageKey(String? key) {
    return switch (key) {
      'terracotta' => NoteInkColor.terracotta,
      'forest' => NoteInkColor.forest,
      'ocean' => NoteInkColor.ocean,
      _ => NoteInkColor.defaultInk,
    };
  }
}

/// Metin ve to-do maddeleri için tema duyarlı vurgu arka planı tokenları.
enum NoteHighlightColor {
  none('none'),
  amber('amber'),
  mint('mint'),
  blush('blush');

  const NoteHighlightColor(this.storageKey);

  final String storageKey;

  static NoteHighlightColor fromStorageKey(String? key) {
    return switch (key) {
      'amber' => NoteHighlightColor.amber,
      'mint' => NoteHighlightColor.mint,
      'blush' => NoteHighlightColor.blush,
      _ => NoteHighlightColor.none,
    };
  }
}

/// Bir metin parçasının satır içi biçimlendirme nitelikleri.
class SegmentStyle extends Equatable {
  const SegmentStyle({
    this.isBold = false,
    this.isItalic = false,
    this.isUnderline = false,
    this.isStrikethrough = false,
    this.inkColor = NoteInkColor.defaultInk,
    this.highlightColor = NoteHighlightColor.none,
    this.fontSize,
  });

  static const SegmentStyle plain = SegmentStyle();

  final bool isBold;
  final bool isItalic;
  final bool isUnderline;
  final bool isStrikethrough;
  final NoteInkColor inkColor;
  final NoteHighlightColor highlightColor;
  final double? fontSize;

  bool get isPlain => this == plain;

  SegmentStyle copyWith({
    bool? isBold,
    bool? isItalic,
    bool? isUnderline,
    bool? isStrikethrough,
    NoteInkColor? inkColor,
    NoteHighlightColor? highlightColor,
    double? fontSize,
    bool clearFontSize = false,
  }) {
    return SegmentStyle(
      isBold: isBold ?? this.isBold,
      isItalic: isItalic ?? this.isItalic,
      isUnderline: isUnderline ?? this.isUnderline,
      isStrikethrough: isStrikethrough ?? this.isStrikethrough,
      inkColor: inkColor ?? this.inkColor,
      highlightColor: highlightColor ?? this.highlightColor,
      fontSize: clearFontSize ? null : (fontSize ?? this.fontSize),
    );
  }

  @override
  List<Object?> get props => [
        isBold,
        isItalic,
        isUnderline,
        isStrikethrough,
        inkColor,
        highlightColor,
        fontSize,
      ];
}

/// Aynı stile sahip ardışık metin parçasını temsil eden varlık.
class StyledSegmentEntity extends Equatable {
  const StyledSegmentEntity({
    required this.text,
    this.style = SegmentStyle.plain,
  });

  final String text;
  final SegmentStyle style;

  StyledSegmentEntity copyWith({
    String? text,
    SegmentStyle? style,
  }) {
    return StyledSegmentEntity(
      text: text ?? this.text,
      style: style ?? this.style,
    );
  }

  @override
  List<Object?> get props => [text, style];
}
