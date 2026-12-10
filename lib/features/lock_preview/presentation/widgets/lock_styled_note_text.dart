import 'package:kilit_not/core/theme/app_theme_extension.dart';
import 'package:kilit_not/features/note/domain/entities/note_text_alignment.dart';
import 'package:kilit_not/features/note/domain/entities/styled_segment_entity.dart';
import 'package:material_ui/material_ui.dart';

/// Biçimlendirilmiş segment listesini kilit ekranı widget kartı içinde render eder.
class LockStyledNoteText extends StatelessWidget {
  const LockStyledNoteText({
    super.key,
    required this.segments,
    required this.alignment,
    required this.fontSize,
    required this.baseColor,
    required this.onGlass,
    this.maxLines,
  });

  final List<StyledSegmentEntity> segments;
  final NoteTextAlignment alignment;
  final double fontSize;
  final Color baseColor;
  final bool onGlass;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final baseStyle = context.textTheme.bodyMedium?.copyWith(
          fontSize: fontSize,
          height: 1.5,
          color: baseColor,
        ) ??
        TextStyle(fontSize: fontSize, height: 1.5, color: baseColor);

    final palette =
        onGlass ? KilitNotThemeExtension.dark : context.kilitTheme;

    return RichText(
      textAlign: alignment == NoteTextAlignment.center
          ? TextAlign.center
          : TextAlign.start,
      maxLines: maxLines,
      overflow: maxLines != null ? TextOverflow.ellipsis : TextOverflow.clip,
      text: TextSpan(
        style: baseStyle,
        children: segments
            .map(
              (segment) => TextSpan(
                text: segment.text,
                style: _mapStyle(baseStyle, segment.style, palette),
              ),
            )
            .toList(growable: false),
      ),
    );
  }

  TextStyle _mapStyle(
    TextStyle baseStyle,
    SegmentStyle style,
    KilitNotThemeExtension palette,
  ) {
    final decorations = <TextDecoration>[];
    if (style.isUnderline) decorations.add(TextDecoration.underline);
    if (style.isStrikethrough) decorations.add(TextDecoration.lineThrough);

    final Color? ink = switch (style.inkColor) {
      NoteInkColor.defaultInk => baseStyle.color,
      NoteInkColor.terracotta => palette.inkTerracotta,
      NoteInkColor.forest => palette.inkForest,
      NoteInkColor.ocean => palette.inkOcean,
    };

    final Color? highlight = switch (style.highlightColor) {
      NoteHighlightColor.none => null,
      NoteHighlightColor.amber => palette.highlightAmber,
      NoteHighlightColor.mint => palette.highlightMint,
      NoteHighlightColor.blush => palette.highlightBlush,
    };

    return baseStyle.copyWith(
      fontWeight: style.isBold ? FontWeight.w700 : baseStyle.fontWeight,
      fontStyle: style.isItalic ? FontStyle.italic : FontStyle.normal,
      decoration: decorations.isEmpty
          ? TextDecoration.none
          : TextDecoration.combine(decorations),
      color: ink,
      backgroundColor: highlight,
    );
  }
}
