import 'package:kilit_not/core/constants/editor_constants.dart';
import 'package:kilit_not/features/note/data/models/styled_segment_model.dart';
import 'package:kilit_not/features/note/data/models/todo_item_model.dart';
import 'package:kilit_not/features/note/domain/entities/note_entity.dart';
import 'package:kilit_not/features/note/domain/entities/note_text_alignment.dart';

/// `NoteEntity` için JSON serileştirme modeli.
class NoteModel extends NoteEntity {
  const NoteModel({
    super.title,
    super.segments,
    super.todos,
    super.fontSize,
    super.alignment,
    super.reminderTime,
    super.updatedAt,
  });

  factory NoteModel.fromEntity(NoteEntity entity) {
    return NoteModel(
      title: entity.title,
      segments: entity.segments,
      todos: entity.todos,
      fontSize: entity.fontSize,
      alignment: entity.alignment,
      reminderTime: entity.reminderTime,
      updatedAt: entity.updatedAt,
    );
  }

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    final rawSegments = json['segments'];
    final parsedSegments = <StyledSegmentModel>[];
    if (rawSegments is List) {
      for (final item in rawSegments) {
        if (item is Map<String, dynamic>) {
          parsedSegments.add(StyledSegmentModel.fromJson(item));
        } else if (item is Map) {
          parsedSegments.add(
            StyledSegmentModel.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    final rawTodos = json['todos'];
    final parsedTodos = <TodoItemModel>[];
    if (rawTodos is List) {
      for (final item in rawTodos) {
        if (item is Map<String, dynamic>) {
          parsedTodos.add(TodoItemModel.fromJson(item));
        } else if (item is Map) {
          parsedTodos.add(
            TodoItemModel.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    final rawFontSize = json['fontSize'];
    final parsedFontSize = rawFontSize is num
        ? rawFontSize
            .toDouble()
            .clamp(EditorConstants.minFontSize, EditorConstants.maxFontSize)
            .toDouble()
        : EditorConstants.defaultFontSize;

    final rawUpdatedAt = json['updatedAt'];
    final parsedUpdatedAt =
        rawUpdatedAt is String ? DateTime.tryParse(rawUpdatedAt) : null;

    return NoteModel(
      title: json['title'] is String ? json['title'] as String : '',
      segments: parsedSegments,
      todos: parsedTodos,
      fontSize: parsedFontSize,
      alignment: NoteTextAlignment.fromStorageKey(json['alignment'] as String?),
      reminderTime:
          json['reminderTime'] is String ? json['reminderTime'] as String : null,
      updatedAt: parsedUpdatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'segments': segments
            .map((s) => StyledSegmentModel.fromEntity(s).toJson())
            .toList(growable: false),
        'todos': todos
            .map((t) => TodoItemModel.fromEntity(t).toJson())
            .toList(growable: false),
        'fontSize': fontSize,
        'alignment': alignment.storageKey,
        'reminderTime': reminderTime,
        'updatedAt': updatedAt?.toIso8601String(),
      };
}
