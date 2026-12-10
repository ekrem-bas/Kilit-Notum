import 'package:equatable/equatable.dart';
import 'package:kilit_notum/features/note/domain/entities/note_text_alignment.dart';
import 'package:kilit_notum/features/note/domain/entities/styled_segment_entity.dart';

sealed class NoteEvent extends Equatable {
  const NoteEvent();

  @override
  List<Object?> get props => [];
}

final class NoteLoaded extends NoteEvent {
  const NoteLoaded();
}

final class NoteTitleChanged extends NoteEvent {
  const NoteTitleChanged(this.title);

  final String title;

  @override
  List<Object?> get props => [title];
}

final class NoteBodySegmentsChanged extends NoteEvent {
  const NoteBodySegmentsChanged(this.segments);

  final List<StyledSegmentEntity> segments;

  @override
  List<Object?> get props => [segments];
}

final class NoteFontSizeIncreased extends NoteEvent {
  const NoteFontSizeIncreased();
}

final class NoteFontSizeDecreased extends NoteEvent {
  const NoteFontSizeDecreased();
}

final class NoteAlignmentChanged extends NoteEvent {
  const NoteAlignmentChanged(this.alignment);

  final NoteTextAlignment alignment;

  @override
  List<Object?> get props => [alignment];
}

final class NoteReminderTimeChanged extends NoteEvent {
  const NoteReminderTimeChanged(this.reminderTime);

  final String? reminderTime;

  @override
  List<Object?> get props => [reminderTime];
}

final class NoteTodoAdded extends NoteEvent {
  const NoteTodoAdded({this.text = ''});

  final String text;

  @override
  List<Object?> get props => [text];
}

final class NoteTodoToggled extends NoteEvent {
  const NoteTodoToggled(this.todoId);

  final String todoId;

  @override
  List<Object?> get props => [todoId];
}

final class NoteTodoTextChanged extends NoteEvent {
  const NoteTodoTextChanged({
    required this.todoId,
    required this.text,
  });

  final String todoId;
  final String text;

  @override
  List<Object?> get props => [todoId, text];
}

final class NoteTodoHighlightChanged extends NoteEvent {
  const NoteTodoHighlightChanged({
    required this.todoId,
    required this.highlightColor,
  });

  final String todoId;
  final NoteHighlightColor highlightColor;

  @override
  List<Object?> get props => [todoId, highlightColor];
}

final class NoteTodoDeleted extends NoteEvent {
  const NoteTodoDeleted(this.todoId);

  final String todoId;

  @override
  List<Object?> get props => [todoId];
}

final class NoteSaved extends NoteEvent {
  const NoteSaved();
}

final class NoteAutoSaved extends NoteEvent {
  const NoteAutoSaved();
}

final class NoteSaveFeedbackDismissed extends NoteEvent {
  const NoteSaveFeedbackDismissed();
}

final class NoteCleared extends NoteEvent {
  const NoteCleared({this.preservedFontSize});

  final double? preservedFontSize;

  @override
  List<Object?> get props => [preservedFontSize];
}
