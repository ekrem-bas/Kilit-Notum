import 'package:kilit_notum/core/theme/app_theme_extension.dart';
import 'package:kilit_notum/features/note/domain/entities/note_text_alignment.dart';
import 'package:kilit_notum/features/note/domain/entities/styled_segment_entity.dart';
import 'package:kilit_notum/features/note/presentation/controllers/rich_note_text_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Biçimlendirilmiş segment listesini kilit ekranı widget kartı içinde render eder.
/// Satır içi checkbox (`☐ ` / `☑ `) satırlarını da tema ve tamamlanma tercihine göre işler.
class LockStyledNoteText extends StatelessWidget {
  const LockStyledNoteText({
    super.key,
    required this.segments,
    required this.alignment,
    required this.fontSize,
    required this.baseColor,
    required this.onGlass,
    this.showCompletedTodos = true,
    this.maxLines,
  });

  final List<StyledSegmentEntity> segments;
  final NoteTextAlignment alignment;
  final double fontSize;
  final Color baseColor;
  final bool onGlass;
  final bool showCompletedTodos;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final baseStyle =
        context.textTheme.bodyMedium?.copyWith(
          fontSize: fontSize,
          height: 1.5,
          color: baseColor,
        ) ??
        TextStyle(fontSize: fontSize, height: 1.5, color: baseColor);

    final palette = onGlass ? KilitNotThemeExtension.dark : context.kilitTheme;
    final colorScheme = context.colorScheme;

    final lines = _splitSegmentsIntoLines(segments);
    final spans = <InlineSpan>[];
    var addedLine = false;

    for (final line in lines) {
      final lineText = line.map((s) => s.text).join();
      final isCheckedLine = lineText.startsWith(
        RichNoteTextController.checkedBoxPrefix,
      );
      final isUncheckedLine = lineText.startsWith(
        RichNoteTextController.uncheckedBoxPrefix,
      );

      if (isCheckedLine && !showCompletedTodos) {
        continue;
      }

      if (addedLine) {
        spans.add(const TextSpan(text: '\n'));
      }
      addedLine = true;

      if (!isCheckedLine && !isUncheckedLine) {
        for (final seg in line) {
          spans.add(
            TextSpan(
              text: seg.text,
              style: _mapStyle(baseStyle, seg.style, palette),
            ),
          );
        }
        continue;
      }

      // Yuvarlak checkbox glifini metin boyutuna göre ölçeklenmiş ikon olarak çiz.
      final lineFontSize = line.isNotEmpty
          ? (line.first.style.fontSize ?? fontSize)
          : fontSize;
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Icon(
            isCheckedLine
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            size: lineFontSize * RichNoteTextController.checkboxScaleFactor,
            color: isCheckedLine
                ? (onGlass ? palette.inkForest : colorScheme.secondary)
                : baseColor.withValues(alpha: 0.78),
          ),
        ),
      );

      final remainder = _sliceLineSegments(line, 1);
      for (final seg in remainder) {
        final mapped = _mapStyle(baseStyle, seg.style, palette);
        spans.add(
          TextSpan(
            text: seg.text,
            style: isCheckedLine
                ? mapped.copyWith(
                    color: baseColor.withValues(alpha: 0.65),
                    decoration: TextDecoration.lineThrough,
                  )
                : mapped,
          ),
        );
      }
    }

    return RichText(
      textAlign: alignment == NoteTextAlignment.center
          ? TextAlign.center
          : TextAlign.start,
      maxLines: maxLines,
      overflow: maxLines != null ? TextOverflow.ellipsis : TextOverflow.clip,
      text: TextSpan(style: baseStyle, children: spans),
    );
  }

  List<List<StyledSegmentEntity>> _splitSegmentsIntoLines(
    List<StyledSegmentEntity> input,
  ) {
    final lines = <List<StyledSegmentEntity>>[[]];
    for (final seg in input) {
      final parts = seg.text.split('\n');
      for (var i = 0; i < parts.length; i++) {
        if (parts[i].isNotEmpty) {
          lines.last.add(StyledSegmentEntity(text: parts[i], style: seg.style));
        }
        if (i < parts.length - 1) {
          lines.add([]);
        }
      }
    }
    return lines;
  }

  List<StyledSegmentEntity> _sliceLineSegments(
    List<StyledSegmentEntity> line,
    int startOffset,
  ) {
    final result = <StyledSegmentEntity>[];
    var remainingSkip = startOffset;
    for (final seg in line) {
      if (remainingSkip >= seg.text.length) {
        remainingSkip -= seg.text.length;
        continue;
      }
      final sliced = remainingSkip > 0
          ? seg.text.substring(remainingSkip)
          : seg.text;
      remainingSkip = 0;
      if (sliced.isNotEmpty) {
        result.add(StyledSegmentEntity(text: sliced, style: seg.style));
      }
    }
    return result;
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
      fontSize: style.fontSize ?? baseStyle.fontSize,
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
