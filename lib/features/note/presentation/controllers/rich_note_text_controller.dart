import 'package:kilit_notum/core/constants/editor_constants.dart';
import 'package:kilit_notum/core/theme/app_theme_extension.dart';
import 'package:kilit_notum/features/note/domain/entities/styled_segment_entity.dart';
import 'package:material_ui/material_ui.dart';

/// Satır içi biçimlendirmeyi (kalın, italik, altı/üstü çizili, mürekkep, vurgu)
/// ve satır içi checkbox (`☐ ` / `☑ `) akışını yöneten hafif `TextEditingController`.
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
  static const String uncheckedBoxPrefix = '☐ ';
  static const String checkedBoxPrefix = '☑ ';
  static const double checkboxScaleFactor = 1.25;
  static const double checkboxBaselineOffsetFactor = 0.26;

  VoidCallback? onDocumentChanged;

  final List<SegmentStyle> _charStyles = [];
  SegmentStyle _activeStyle = SegmentStyle.plain;
  bool _hasPendingTypingStyle = false;

  SegmentStyle get activeStyle => _activeStyle;

  bool get isCurrentLineCheckbox {
    final lineStart = _currentLineStart();
    return value.text.startsWith(uncheckedBoxPrefix, lineStart) ||
        value.text.startsWith(checkedBoxPrefix, lineStart);
  }

  bool get isCurrentLineBullet {
    final lineStart = _currentLineStart();
    return value.text.startsWith(_bulletPrefix, lineStart);
  }

  int _currentLineStart() {
    final currentText = value.text;
    final sel = value.selection;
    final cursor = sel.isValid
        ? sel.baseOffset.clamp(0, currentText.length)
        : currentText.length;
    return _lineStartForOffset(currentText, cursor);
  }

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
    _activeStyle = _charStyles.isNotEmpty
        ? _charStyles.last
        : SegmentStyle.plain;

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
      if (_tryHandleDashSpaceToBullet(oldText, newText, newValue.selection)) {
        return;
      }
      if (_tryHandleListPrefixEnter(oldText, newText, newValue.selection)) {
        return;
      }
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
      final target = _activeStyle.highlightColor == color
          ? NoteHighlightColor.none
          : color;
      _applyStyleTransform((s) => s.copyWith(highlightColor: target));
    }
  }

  void clearFormatting() {
    _applyStyleTransform((_) => SegmentStyle.plain);
  }

  /// Seçili metnin veya imleçten sonraki yazının font boyutunu artırır.
  void increaseFontSize(double fallbackFontSize) =>
      _stepFontSize(EditorConstants.fontSizeStep, fallbackFontSize);

  /// Seçili metnin veya imleçten sonraki yazının font boyutunu azaltır.
  void decreaseFontSize(double fallbackFontSize) =>
      _stepFontSize(-EditorConstants.fontSizeStep, fallbackFontSize);

  void _stepFontSize(double delta, double fallbackFontSize) {
    final range = _normalizedSelectionRange();
    if (range != null) {
      _applyStyleTransform((s) {
        final current = s.fontSize ?? fallbackFontSize;
        final next = (current + delta)
            .clamp(EditorConstants.minFontSize, EditorConstants.maxFontSize)
            .toDouble();
        return s.copyWith(fontSize: next);
      });
      return;
    }

    final current = _activeStyle.fontSize ?? fallbackFontSize;
    final next = (current + delta)
        .clamp(EditorConstants.minFontSize, EditorConstants.maxFontSize)
        .toDouble();
    _applyStyleTransform((s) => s.copyWith(fontSize: next));
  }

  /// İmlecin bulunduğu satıra `• ` madde işareti ekler veya varsa kaldırır.
  void toggleBulletOnCurrentLine() {
    final currentText = value.text;
    final sel = value.selection;
    final cursor = sel.isValid
        ? sel.baseOffset.clamp(0, currentText.length)
        : currentText.length;

    final actualLineStart = _lineStartForOffset(currentText, cursor);
    final hasBullet = currentText.startsWith(_bulletPrefix, actualLineStart);

    if (hasBullet) {
      final prefixLen = _bulletPrefix.length;
      final nextText = currentText.replaceRange(
        actualLineStart,
        actualLineStart + prefixLen,
        '',
      );
      _alignStylesLength(currentText.length);
      _charStyles.removeRange(actualLineStart, actualLineStart + prefixLen);
      final nextCursor = (cursor - prefixLen).clamp(
        actualLineStart,
        nextText.length,
      );
      _commitProgrammaticValue(nextText, nextCursor);
      return;
    }

    if (currentText.startsWith(uncheckedBoxPrefix, actualLineStart) ||
        currentText.startsWith(checkedBoxPrefix, actualLineStart)) {
      final nextText = currentText.replaceRange(
        actualLineStart,
        actualLineStart + 2,
        _bulletPrefix,
      );
      _commitProgrammaticValue(nextText, cursor.clamp(0, nextText.length));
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
    _alignStylesLength(currentText.length);
    _charStyles.insertAll(
      actualLineStart,
      List<SegmentStyle>.filled(_bulletPrefix.length, prefixStyle),
    );
    final nextCursor = (cursor + _bulletPrefix.length).clamp(
      0,
      nextText.length,
    );
    _commitProgrammaticValue(nextText, nextCursor);
  }

  /// İmlecin bulunduğu satıra `☐ ` checkbox ekler, varsa kaldırır.
  void toggleCheckboxOnCurrentLine() {
    final currentText = value.text;
    final sel = value.selection;
    final cursor = sel.isValid
        ? sel.baseOffset.clamp(0, currentText.length)
        : currentText.length;

    final actualLineStart = _lineStartForOffset(currentText, cursor);
    _alignStylesLength(currentText.length);

    final hasUnchecked = currentText.startsWith(
      uncheckedBoxPrefix,
      actualLineStart,
    );
    final hasChecked = currentText.startsWith(
      checkedBoxPrefix,
      actualLineStart,
    );

    if (hasUnchecked || hasChecked) {
      const prefixLen = 2;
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
      _commitProgrammaticValue(nextText, nextCursor);
      return;
    }

    if (currentText.startsWith(_bulletPrefix, actualLineStart)) {
      final nextText = currentText.replaceRange(
        actualLineStart,
        actualLineStart + _bulletPrefix.length,
        uncheckedBoxPrefix,
      );
      _commitProgrammaticValue(nextText, cursor.clamp(0, nextText.length));
      return;
    }

    final nextText = currentText.replaceRange(
      actualLineStart,
      actualLineStart,
      uncheckedBoxPrefix,
    );
    _charStyles.insertAll(
      actualLineStart,
      List<SegmentStyle>.filled(uncheckedBoxPrefix.length, SegmentStyle.plain),
    );
    final nextCursor = (cursor + uncheckedBoxPrefix.length).clamp(
      0,
      nextText.length,
    );
    _commitProgrammaticValue(nextText, nextCursor);
  }

  /// Kullanıcı doğrudan satır başındaki `☐` / `☑` karakterine dokunduğunda durumu değiştirir.
  bool toggleCheckboxCheckedAtCursorTap() {
    final currentText = value.text;
    final sel = value.selection;
    if (!sel.isValid || !sel.isCollapsed) return false;

    final cursor = sel.baseOffset.clamp(0, currentText.length);
    final lineStart = _lineStartForOffset(currentText, cursor);
    if (cursor > lineStart + 1) return false;

    final isUnchecked = currentText.startsWith(uncheckedBoxPrefix, lineStart);
    final isChecked = currentText.startsWith(checkedBoxPrefix, lineStart);
    if (!isUnchecked && !isChecked) return false;

    final replacement = isUnchecked ? '☑' : '☐';
    final nextText = currentText.replaceRange(
      lineStart,
      lineStart + 1,
      replacement,
    );
    final nextCursor = (lineStart + 2).clamp(0, nextText.length);
    _commitProgrammaticValue(nextText, nextCursor);
    return true;
  }

  bool _tryHandleDashSpaceToBullet(
    String oldText,
    String newText,
    TextSelection newSelection,
  ) {
    if (!newSelection.isValid || !newSelection.isCollapsed) return false;

    final insertOffset = newSelection.baseOffset - 1;
    if (insertOffset < 0 ||
        insertOffset > oldText.length ||
        newText.length != oldText.length + 1 ||
        newText.codeUnitAt(insertOffset) != 0x20) {
      return false;
    }

    final lineStart = _lineStartForOffset(oldText, insertOffset);
    if (insertOffset != lineStart + 1 ||
        oldText.codeUnitAt(lineStart) != 0x2D) {
      return false;
    }

    _alignStylesLength(oldText.length);
    final style = lineStart < _charStyles.length
        ? _charStyles[lineStart]
        : _activeStyle;
    final nextText = oldText.replaceRange(
      lineStart,
      lineStart + 1,
      _bulletPrefix,
    );
    _charStyles.replaceRange(
      lineStart,
      lineStart + 1,
      List<SegmentStyle>.filled(_bulletPrefix.length, style),
    );
    _commitProgrammaticValue(nextText, lineStart + _bulletPrefix.length);
    return true;
  }

  bool _tryHandleListPrefixEnter(
    String oldText,
    String newText,
    TextSelection newSelection,
  ) {
    if (!newSelection.isValid || !newSelection.isCollapsed) return false;

    final insertOffset = newSelection.baseOffset - 1;
    if (insertOffset < 0 ||
        insertOffset > oldText.length ||
        newText.length != oldText.length + 1 ||
        newText.codeUnitAt(insertOffset) != 0x0A) {
      return false;
    }

    final prevLineStart = _lineStartForOffset(oldText, insertOffset);
    final String? continuationPrefix;
    if (oldText.startsWith(uncheckedBoxPrefix, prevLineStart) ||
        oldText.startsWith(checkedBoxPrefix, prevLineStart)) {
      continuationPrefix = uncheckedBoxPrefix;
    } else if (oldText.startsWith(_bulletPrefix, prevLineStart)) {
      continuationPrefix = _bulletPrefix;
    } else {
      return false;
    }

    final contentStart = prevLineStart + 2;
    if (insertOffset < contentStart) return false;

    final lineContent = oldText.substring(contentStart, insertOffset);
    _alignStylesLength(oldText.length);

    if (lineContent.trim().isEmpty) {
      // Boş checkbox veya bullet satırında tekrar Enter -> öneki kaldır.
      final nextText = oldText.replaceRange(prevLineStart, insertOffset, '');
      _charStyles.removeRange(prevLineStart, insertOffset);
      _commitProgrammaticValue(nextText, prevLineStart);
      return true;
    }

    // Dolu checkbox veya bullet satırında Enter -> alt satıra yeni önek ekle.
    final continuation = '\n$continuationPrefix';
    final nextText = oldText.replaceRange(
      insertOffset,
      insertOffset,
      continuation,
    );
    _charStyles.insertAll(
      insertOffset,
      List<SegmentStyle>.filled(continuation.length, SegmentStyle.plain),
    );
    _commitProgrammaticValue(nextText, insertOffset + continuation.length);
    return true;
  }

  void _commitProgrammaticValue(String nextText, int nextCursor) {
    _hasPendingTypingStyle = false;
    super.value = TextEditingValue(
      text: nextText,
      selection: TextSelection.collapsed(offset: nextCursor),
    );
    _syncActiveStyleFromSelection(value.selection);
    onDocumentChanged?.call();
  }

  int _lineStartForOffset(String text, int offset) {
    final safeOffset = offset.clamp(0, text.length);
    if (safeOffset == 0) return 0;
    final prevNewline = text.lastIndexOf('\n', safeOffset - 1);
    return prevNewline == -1 ? 0 : prevNewline + 1;
  }

  (int, int) _computeCommonAffixes(String oldText, String newText) {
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
    return (prefix, suffix);
  }

  void _alignStylesLength(int targetLength) {
    while (_charStyles.length < targetLength) {
      _charStyles.add(SegmentStyle.plain);
    }
    if (_charStyles.length > targetLength) {
      _charStyles.removeRange(targetLength, _charStyles.length);
    }
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final baseStyle = style ?? const TextStyle();
    final colorScheme = Theme.of(context).colorScheme;
    final themeExt =
        Theme.of(context).extension<KilitNotThemeExtension>() ??
        KilitNotThemeExtension.light;
    final currentText = value.text;

    if (currentText.isEmpty) {
      return TextSpan(style: baseStyle, text: '');
    }

    final lineRoles = _computeInlineCheckboxRoles(currentText);
    final composing = value.composing;
    final hasValidComposing =
        withComposing && composing.isValid && !composing.isCollapsed;

    final children = <InlineSpan>[];
    var runStart = 0;
    var runStyle = _styleAt(0);
    var runRole = lineRoles[0];
    var runComposing =
        hasValidComposing && 0 >= composing.start && 0 < composing.end;

    for (var i = 1; i < currentText.length; i++) {
      final charStyle = _styleAt(i);
      final charRole = lineRoles[i];
      final charComposing =
          hasValidComposing && i >= composing.start && i < composing.end;

      if (charStyle != runStyle ||
          charRole != runRole ||
          charComposing != runComposing) {
        children.add(
          TextSpan(
            text: _displayTextForRun(
              currentText.substring(runStart, i),
              runRole,
            ),
            style: _toFlutterTextStyle(
              baseStyle: baseStyle,
              segmentStyle: runStyle,
              themeExt: themeExt,
              colorScheme: colorScheme,
              role: runRole,
              isComposing: runComposing,
            ),
          ),
        );
        runStart = i;
        runStyle = charStyle;
        runRole = charRole;
        runComposing = charComposing;
      }
    }

    children.add(
      TextSpan(
        text: _displayTextForRun(
          currentText.substring(runStart),
          runRole,
        ),
        style: _toFlutterTextStyle(
          baseStyle: baseStyle,
          segmentStyle: runStyle,
          themeExt: themeExt,
          colorScheme: colorScheme,
          role: runRole,
          isComposing: runComposing,
        ),
      ),
    );

    return TextSpan(style: baseStyle, children: children);
  }

  List<_InlineCheckboxRole> _computeInlineCheckboxRoles(String text) {
    final roles = List<_InlineCheckboxRole>.filled(
      text.length,
      _InlineCheckboxRole.normal,
    );
    var lineStart = 0;
    while (lineStart < text.length) {
      final newlineIdx = text.indexOf('\n', lineStart);
      final lineEnd = newlineIdx == -1 ? text.length : newlineIdx;

      if (text.startsWith(uncheckedBoxPrefix, lineStart)) {
        roles[lineStart] = _InlineCheckboxRole.uncheckedGlyph;
      } else if (text.startsWith(checkedBoxPrefix, lineStart)) {
        roles[lineStart] = _InlineCheckboxRole.checkedGlyph;
        for (var i = lineStart + 2; i < lineEnd; i++) {
          roles[i] = _InlineCheckboxRole.completedText;
        }
      }

      if (newlineIdx == -1) break;
      lineStart = newlineIdx + 1;
    }
    return roles;
  }

  String _displayTextForRun(String raw, _InlineCheckboxRole role) {
    if (role == _InlineCheckboxRole.uncheckedGlyph) {
      return String.fromCharCode(Icons.radio_button_unchecked.codePoint);
    }
    if (role == _InlineCheckboxRole.checkedGlyph) {
      return String.fromCharCode(Icons.check_circle.codePoint);
    }
    return raw;
  }

  TextStyle _toFlutterTextStyle({
    required TextStyle baseStyle,
    required SegmentStyle segmentStyle,
    required KilitNotThemeExtension themeExt,
    required ColorScheme colorScheme,
    required _InlineCheckboxRole role,
    required bool isComposing,
  }) {
    final baseFontSize =
        segmentStyle.fontSize ??
        baseStyle.fontSize ??
        EditorConstants.defaultFontSize;
    if (role == _InlineCheckboxRole.uncheckedGlyph) {
      return baseStyle.copyWith(
        fontFamily: Icons.radio_button_unchecked.fontFamily,
        package: Icons.radio_button_unchecked.fontPackage,
        fontSize: baseFontSize * checkboxScaleFactor,
        height: 1.0,
        color: Colors.transparent,
        shadows: [
          Shadow(
            color: colorScheme.outline,
            offset: Offset(0, baseFontSize * checkboxBaselineOffsetFactor),
          ),
        ],
      );
    }
    if (role == _InlineCheckboxRole.checkedGlyph) {
      return baseStyle.copyWith(
        fontFamily: Icons.check_circle.fontFamily,
        package: Icons.check_circle.fontPackage,
        fontSize: baseFontSize * checkboxScaleFactor,
        height: 1.0,
        color: Colors.transparent,
        shadows: [
          Shadow(
            color: colorScheme.secondary,
            offset: Offset(0, baseFontSize * checkboxBaselineOffsetFactor),
          ),
        ],
      );
    }

    final decorations = <TextDecoration>[];
    if (segmentStyle.isUnderline || isComposing) {
      decorations.add(TextDecoration.underline);
    }
    if (segmentStyle.isStrikethrough ||
        role == _InlineCheckboxRole.completedText) {
      decorations.add(TextDecoration.lineThrough);
    }

    final Color? ink =
        role == _InlineCheckboxRole.completedText &&
            segmentStyle.inkColor == NoteInkColor.defaultInk
        ? colorScheme.onSurfaceVariant
        : switch (segmentStyle.inkColor) {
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
      fontSize: segmentStyle.fontSize ?? baseStyle.fontSize,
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
    _alignStylesLength(oldText.length);

    final (prefix, suffix) = _computeCommonAffixes(oldText, newText);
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
      _activeStyle = selection.baseOffset <= 0
          ? SegmentStyle.plain
          : _styleAt(index);
      return;
    }

    final start = selection.start.clamp(0, _charStyles.length - 1);
    _activeStyle = _styleAt(start);
  }
}

enum _InlineCheckboxRole {
  normal,
  uncheckedGlyph,
  checkedGlyph,
  completedText,
}
