import 'package:kilit_not/features/note/domain/entities/styled_segment_entity.dart';
import 'package:kilit_not/features/note/domain/entities/todo_item_entity.dart';

/// `TodoItemEntity` için JSON serileştirme modeli.
class TodoItemModel extends TodoItemEntity {
  const TodoItemModel({
    required super.id,
    required super.text,
    super.isCompleted,
    super.highlightColor,
  });

  factory TodoItemModel.fromEntity(TodoItemEntity entity) {
    return TodoItemModel(
      id: entity.id,
      text: entity.text,
      isCompleted: entity.isCompleted,
      highlightColor: entity.highlightColor,
    );
  }

  factory TodoItemModel.fromJson(Map<String, dynamic> json) {
    return TodoItemModel(
      id: json['id'] is String ? json['id'] as String : '',
      text: json['text'] is String ? json['text'] as String : '',
      isCompleted:
          json['isCompleted'] is bool ? json['isCompleted'] as bool : false,
      highlightColor: NoteHighlightColor.fromStorageKey(
        json['highlightColor'] as String?,
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'isCompleted': isCompleted,
        'highlightColor': highlightColor.storageKey,
      };
}
