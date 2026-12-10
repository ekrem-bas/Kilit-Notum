import 'package:equatable/equatable.dart';
import 'package:kilit_notum/features/note/domain/entities/styled_segment_entity.dart';

/// Yapılacaklar listesindeki tek bir maddeyi temsil eden domain varlığı.
class TodoItemEntity extends Equatable {
  const TodoItemEntity({
    required this.id,
    required this.text,
    this.isCompleted = false,
    this.highlightColor = NoteHighlightColor.none,
  });

  final String id;
  final String text;
  final bool isCompleted;
  final NoteHighlightColor highlightColor;

  TodoItemEntity copyWith({
    String? id,
    String? text,
    bool? isCompleted,
    NoteHighlightColor? highlightColor,
  }) {
    return TodoItemEntity(
      id: id ?? this.id,
      text: text ?? this.text,
      isCompleted: isCompleted ?? this.isCompleted,
      highlightColor: highlightColor ?? this.highlightColor,
    );
  }

  @override
  List<Object?> get props => [id, text, isCompleted, highlightColor];
}
