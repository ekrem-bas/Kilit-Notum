import 'package:kilit_not/core/theme/app_theme_extension.dart';
import 'package:kilit_not/features/note/domain/entities/styled_segment_entity.dart';
import 'package:material_ui/material_ui.dart';

/// Satır içi biçimlendirmeyi (kalın, italik, altı/üstü çizili, mürekkep, vurgu)
/// karakter bazlı stil listesiyle yöneten hafif `TextEditingController`.
class RichNoteTextController extends TextEditingController {
  RichNoteTextController({
    List<StyledSegmentEntity> initialSegments = const [],
    this.onDocumentChanged,
  }) : super() {
    if (initialSegments.isNotEmpty) {
      loadFromSegments(initialSegments);
    }
  }

  static const String _bulletPrefix = '• ';

  VoidCallback? onDocumentChanged;

  final List<SegmentStyle> _charStyles = [];
  SegmentStyle _activeStyle = SegmentStyle.plain;
  bool _hasPendingTypingStyle = false;

  SegmentStyle get activeStyle => _activeStyle;

  /// Kalıcı segment listesinden editörü `onDocumentChanged` tetiklemeden yükler.
  void loadFromSegments(List<StyledSegmentEntity> segments) {
    final buffer = StringBuffer();
    _charStyles.clear();

    for (final segment in segments) {
      if (segment.text.isEmpty) continue;
      buffer.write(segment.text);
      for (var i = 0; i < segment.text.length; i++) {
        _charStyles.add(segment.style);
      }
    }

    final fullText = buffer.toString();
    _hasPendingTypingStyle = false;
    _activeStyle =
        _charStyles.isNotEmpty ? _charStyles.last : SegmentStyle.plain;

    super.value = TextEditingValue(
      text: fullText,
      selection: TextSelection.collapsed(offset: fullText.length),
    );
  }

  /// Mevcut metin ve stilleri ardışık özdeş stilleri birleştirerek segment listesine çevirir.
  List<StyledSegmentEntity> toSegments() {
    final currentText = value.text;
    if (currentText.isEmpty) return const [];

    final result = <StyledSegmentEntity>[];
    var runStart = 0;
    var runStyle = _styleAt(0);

    for (var i = 1; i < currentText.length; i++) {
      final currentStyle = _styleAt(i);
      if (currentStyle != runStyle) {
        result.add(
          StyledSegmentEntity(
            text: currentText.substring(runStart, i),
            style: runStyle,
          ),
        );
        runStart = i;
        runStyle = currentStyle;
      }
    }

    result.add(
      StyledSegmentEntity(
        text: currentText.substring(runStart),
        style: runStyle,
      ),
    );
    return result;
  }

  @override
  set value(TextEditingValue newValue) {
    final oldText = value.text;
    final newText = newValue.text;

    if (oldText != newText) {
      _reconcileStylesOnTextEdit(oldText, newText);
      super.value = newValue;
      _syncActiveStyleFromSelection(newValue.selection);
      onDocumentChanged?.call();
      return;
    }

    final selectionChanged = value.selection != newValue.selection;
    super.value = newValue;
    if (selectionChanged) {
      _hasPendingTypingStyle = false;
      _syncActiveStyleFromSelection(newValue.selection);
    }
  }

  void toggleBold() => _toggleFlag(
        getter: (s) => s.isBold,
        setter: (s, v) => s.copyWith(isBold: v),
      );

  void toggleItalic() => _toggleFlag(
        getter: (s) => s.isItalic,
        setter: (s, v) => s.copyWith(isItalic: v),
      );

  void toggleUnderline() => _toggleFlag(
        getter: (s) => s.isUnderline,
        setter: (s, v) => s.copyWith(isUnderline: v),
      );

  void toggleStrikethrough() => _toggleFlag(
        getter: (s) => s.isStrikethrough,
        setter: (s, v) => s.copyWith(isStrikethrough: v),
      );

  void setInkColor(NoteInkColor color) {
    _applyStyleTransform((s) => s.copyWith(inkColor: color));
  }

  void setHighlightColor(NoteHighlightColor color) {
    final range = _normalizedSelectionRange();
    if (range != null) {
      final allHaveColor = _allInRange(
        range.$1,
        range.$2,
        (s) => s.highlightColor == color,
      );
      final target = allHaveColor ? NoteHighlightColor.none : color;
      _applyStyleTransform((s) => s.copyWith(highlightColor: target));
    } else {
      final target =
          _activeStyle.highlightColor == color ? NoteHighlightColor.none : color;
      _applyStyleTransform((s) => s.copyWith(highlightColor: target));
    }
  }

  void clearFormatting() {
    _applyStyleTransform((_) => SegmentStyle.plain);
  }

  /// İmlecin bulunduğu satıra `• ` madde işareti ekler veya varsa kaldırır.
  void toggleBulletOnCurrentLine() {
    final currentText = value.text;
    final sel = value.selection;
    final cursor = sel.isValid
        ? sel.baseOffset.clamp(0, currentText.length)
        : currentText.length;

    final lineStart = currentText.lastIndexOf('\n', cursor > 0 ? cursor - 1 : 0);
    final actualLineStart = lineStart == -1 ? 0 : lineStart + 1;

    final hasBullet =
        currentText.startsWith(_bulletPrefix, actualLineStart);

    if (hasBullet) {
      final prefixLen = _bulletPrefix.length;
      final nextText = currentText.replaceRange(
        actualLineStart,
        actualLineStart + prefixLen,
        '',
      );
      _charStyles.removeRange(actualLineStart, actualLineStart + prefixLen);
      final nextCursor = (cursor - prefixLen).clamp(
        actualLineStart,
        nextText.length,
      );
      _hasPendingTypingStyle = false;
      super.value = TextEditingValue(
        text: nextText,
        selection: TextSelection.collapsed(offset: nextCursor),
      );
      _syncActiveStyleFromSelection(value.selection);
      onDocumentChanged?.call();
      return;
    }

    final prefixStyle = actualLineStart < _charStyles.length
        ? _charStyles[actualLineStart]
        : _activeStyle;
    final nextText = currentText.replaceRange(
      actualLineStart,
      actualLineStart,
      _bulletPrefix,
    );
    _charStyles.insertAll(
      actualLineStart,
      List<SegmentStyle>.filled(_bulletPrefix.length, prefixStyle),
    );
    final nextCursor = (cursor + _bulletPrefix.length).clamp(0, nextText.length);
    _hasPendingTypingStyle = false;
    super.value = TextEditingValue(
      text: nextText,
      selection: TextSelection.collapsed(offset: nextCursor),
    );
    _syncActiveStyleFromSelection(value.selection);
    onDocumentChanged?.call();
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final baseStyle = style ?? const TextStyle();
    final themeExt =
        Theme.of(context).extension<KilitNotThemeExtension>() ??
        KilitNotThemeExtension.light;
    final currentText = value.text;

    if (currentText.isEmpty) {
      return TextSpan(style: baseStyle, text: '');
    }

    final composing = value.composing;
    final hasValidComposing =
        withComposing && composing.isValid && !composing.isCollapsed;

    final children = <InlineSpan>[];
    var runStart = 0;
    var runStyle = _styleAt(0);
    var runComposing =
        hasValidComposing && 0 >= composing.start && 0 < composing.end;

    for (var i = 1; i < currentText.length; i++) {
      final charStyle = _styleAt(i);
      final charComposing =
          hasValidComposing && i >= composing.start && i < composing.end;

      if (charStyle != runStyle || charComposing != runComposing) {
        children.add(
          TextSpan(
            text: currentText.substring(runStart, i),
            style: _toFlutterTextStyle(
              baseStyle: baseStyle,
              segmentStyle: runStyle,
              themeExt: themeExt,
              isComposing: runComposing,
            ),
          ),
        );
        runStart = i;
        runStyle = charStyle;
        runComposing = charComposing;
      }
    }

    children.add(
      TextSpan(
        text: currentText.substring(runStart),
        style: _toFlutterTextStyle(
          baseStyle: baseStyle,
          segmentStyle: runStyle,
          themeExt: themeExt,
          isComposing: runComposing,
        ),
      ),
    );

    return TextSpan(style: baseStyle, children: children);
  }

  TextStyle _toFlutterTextStyle({
    required TextStyle baseStyle,
    required SegmentStyle segmentStyle,
    required KilitNotThemeExtension themeExt,
    required bool isComposing,
  }) {
    final decorations = <TextDecoration>[];
    if (segmentStyle.isUnderline || isComposing) {
      decorations.add(TextDecoration.underline);
    }
    if (segmentStyle.isStrikethrough) {
      decorations.add(TextDecoration.lineThrough);
    }

    final Color? ink = switch (segmentStyle.inkColor) {
      NoteInkColor.defaultInk => baseStyle.color,
      NoteInkColor.terracotta => themeExt.inkTerracotta,
      NoteInkColor.forest => themeExt.inkForest,
      NoteInkColor.ocean => themeExt.inkOcean,
    };

    final Color? highlight = switch (segmentStyle.highlightColor) {
      NoteHighlightColor.none => null,
      NoteHighlightColor.amber => themeExt.highlightAmber,
      NoteHighlightColor.mint => themeExt.highlightMint,
      NoteHighlightColor.blush => themeExt.highlightBlush,
    };

    return baseStyle.copyWith(
      fontWeight: segmentStyle.isBold ? FontWeight.w700 : baseStyle.fontWeight,
      fontStyle: segmentStyle.isItalic ? FontStyle.italic : FontStyle.normal,
      decoration: decorations.isEmpty
          ? TextDecoration.none
          : TextDecoration.combine(decorations),
      color: ink,
      backgroundColor: highlight,
    );
  }

  void _toggleFlag({
    required bool Function(SegmentStyle) getter,
    required SegmentStyle Function(SegmentStyle, bool) setter,
  }) {
    final range = _normalizedSelectionRange();
    if (range != null) {
      final allSet = _allInRange(range.$1, range.$2, getter);
      _applyStyleTransform((s) => setter(s, !allSet));
      return;
    }

    final current = getter(_activeStyle);
    _applyStyleTransform((s) => setter(s, !current));
  }

  void _applyStyleTransform(
    SegmentStyle Function(SegmentStyle) transform,
  ) {
    final range = _normalizedSelectionRange();
    if (range != null) {
      for (var i = range.$1; i < range.$2; i++) {
        _charStyles[i] = transform(_styleAt(i));
      }
      _activeStyle = _styleAt(range.$1);
      _hasPendingTypingStyle = false;
      notifyListeners();
      onDocumentChanged?.call();
      return;
    }

    _activeStyle = transform(_activeStyle);
    _hasPendingTypingStyle = true;
    notifyListeners();
  }

  (int, int)? _normalizedSelectionRange() {
    final sel = value.selection;
    if (!sel.isValid || sel.isCollapsed) return null;
    final maxLen = value.text.length;
    final start = sel.start.clamp(0, maxLen);
    final end = sel.end.clamp(0, maxLen);
    if (start >= end) return null;
    return (start, end);
  }

  bool _allInRange(int start, int end, bool Function(SegmentStyle) predicate) {
    for (var i = start; i < end; i++) {
      if (!predicate(_styleAt(i))) return false;
    }
    return true;
  }

  SegmentStyle _styleAt(int index) {
    if (index < 0 || index >= _charStyles.length) {
      return SegmentStyle.plain;
    }
    return _charStyles[index];
  }

  void _reconcileStylesOnTextEdit(String oldText, String newText) {
    // Güvenlik: _charStyles uzunluğu oldText ile senkron değilse hizala.
    while (_charStyles.length < oldText.length) {
      _charStyles.add(SegmentStyle.plain);
    }
    if (_charStyles.length > oldText.length) {
      _charStyles.removeRange(oldText.length, _charStyles.length);
    }

    var prefix = 0;
    final minLen = oldText.length < newText.length
        ? oldText.length
        : newText.length;
    while (prefix < minLen &&
        oldText.codeUnitAt(prefix) == newText.codeUnitAt(prefix)) {
      prefix++;
    }

    var suffix = 0;
    while (suffix < (oldText.length - prefix) &&
        suffix < (newText.length - prefix) &&
        oldText.codeUnitAt(oldText.length - 1 - suffix) ==
            newText.codeUnitAt(newText.length - 1 - suffix)) {
      suffix++;
    }

    final removeEnd = oldText.length - suffix;
    final insertCount = newText.length - prefix - suffix;

    final SegmentStyle insertStyle;
    if (_hasPendingTypingStyle) {
      insertStyle = _activeStyle;
    } else if (prefix > 0 && prefix - 1 < _charStyles.length) {
      insertStyle = _charStyles[prefix - 1];
    } else if (prefix < _charStyles.length) {
      insertStyle = _charStyles[prefix];
    } else {
      insertStyle = SegmentStyle.plain;
    }

    _charStyles.replaceRange(
      prefix,
      removeEnd,
      List<SegmentStyle>.filled(insertCount, insertStyle),
    );
    _hasPendingTypingStyle = false;
  }

  void _syncActiveStyleFromSelection(TextSelection selection) {
    if (_hasPendingTypingStyle) return;
    if (!selection.isValid || value.text.isEmpty) {
      _activeStyle = SegmentStyle.plain;
      return;
    }

    if (selection.isCollapsed) {
      final index = (selection.baseOffset - 1).clamp(0, _charStyles.length - 1);
      _activeStyle =
          selection.baseOffset <= 0 ? SegmentStyle.plain : _styleAt(index);
      return;
    }

    final start = selection.start.clamp(0, _charStyles.length - 1);
    _activeStyle = _styleAt(start);
  }
}
