import 'package:equatable/equatable.dart';
import 'package:kilit_not/core/constants/editor_constants.dart';
import 'package:kilit_not/core/utils/turkish_date_formatter.dart';
import 'package:kilit_not/features/note/domain/entities/note_text_alignment.dart';
import 'package:kilit_not/features/note/domain/entities/styled_segment_entity.dart';
import 'package:kilit_not/features/note/domain/entities/todo_item_entity.dart';

/// Kilit ekranında gösterilen tekil notu ve yapılacaklar listesini temsil eder.
class NoteEntity extends Equatable {
  const NoteEntity({
    this.title = '',
    this.segments = const [],
    this.todos = const [],
    this.fontSize = EditorConstants.defaultFontSize,
    this.alignment = NoteTextAlignment.left,
    this.reminderTime,
    this.updatedAt,
  });

  static const NoteEntity empty = NoteEntity();

  final String title;
  final List<StyledSegmentEntity> segments;
  final List<TodoItemEntity> todos;
  final double fontSize;
  final NoteTextAlignment alignment;
  final String? reminderTime;
  final DateTime? updatedAt;

  String get plainBody => segments.map((s) => s.text).join();

  bool get isEmpty =>
      title.trim().isEmpty && plainBody.trim().isEmpty && todos.isEmpty;

  /// Kullanıcı saat seçtiyse onu, seçmediyse son kayıt saatini (`HH:mm`) döndürür.
  String? get displayTimeBadge {
    if (reminderTime != null && reminderTime!.trim().isNotEmpty) {
      return reminderTime!.trim();
    }
    if (updatedAt != null) {
      return TurkishDateFormatter.formatTime(updatedAt!);
    }
    return null;
  }

  NoteEntity copyWith({
    String? title,
    List<StyledSegmentEntity>? segments,
    List<TodoItemEntity>? todos,
    double? fontSize,
    NoteTextAlignment? alignment,
    String? reminderTime,
    bool clearReminderTime = false,
    DateTime? updatedAt,
    bool clearUpdatedAt = false,
  }) {
    final clampedFontSize = (fontSize ?? this.fontSize)
        .clamp(EditorConstants.minFontSize, EditorConstants.maxFontSize)
        .toDouble();

    return NoteEntity(
      title: title ?? this.title,
      segments: segments ?? this.segments,
      todos: todos ?? this.todos,
      fontSize: clampedFontSize,
      alignment: alignment ?? this.alignment,
      reminderTime:
          clearReminderTime ? null : (reminderTime ?? this.reminderTime),
      updatedAt: clearUpdatedAt ? null : (updatedAt ?? this.updatedAt),
    );
  }

  /// Native widget senkronizasyon servisine gönderilecek serileştirilebilir veri.
  Map<String, dynamic> toSyncPayload() => {
        'title': title,
        'plainBody': plainBody,
        'segments': segments
            .map(
              (s) => {
                'text': s.text,
                'isBold': s.style.isBold,
                'isItalic': s.style.isItalic,
                'isUnderline': s.style.isUnderline,
                'isStrikethrough': s.style.isStrikethrough,
                'inkColor': s.style.inkColor.storageKey,
                'highlightColor': s.style.highlightColor.storageKey,
                if (s.style.fontSize != null) 'fontSize': s.style.fontSize,
              },
            )
            .toList(growable: false),
        'todos': todos
            .map(
              (t) => {
                'id': t.id,
                'text': t.text,
                'isCompleted': t.isCompleted,
                'highlightColor': t.highlightColor.storageKey,
              },
            )
            .toList(growable: false),
        'fontSize': fontSize,
        'alignment': alignment.storageKey,
        'displayTimeBadge': displayTimeBadge,
        'updatedAt': updatedAt?.toIso8601String(),
      };

  @override
  List<Object?> get props => [
        title,
        segments,
        todos,
        fontSize,
        alignment,
        reminderTime,
        updatedAt,
      ];
}
