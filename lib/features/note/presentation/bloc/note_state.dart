import 'package:equatable/equatable.dart';
import 'package:kilit_notum/core/constants/app_strings.dart';
import 'package:kilit_notum/features/note/domain/entities/note_entity.dart';

enum NoteStatus { initial, loading, loaded, saving, failure }

class NoteState extends Equatable {
  const NoteState({
    this.status = NoteStatus.initial,
    this.note = NoteEntity.empty,
    this.savedNote = NoteEntity.empty,
    this.showSaveFeedback = false,
    this.errorMessage,
  });

  final NoteStatus status;
  final NoteEntity note;
  final NoteEntity savedNote;
  final bool showSaveFeedback;
  final String? errorMessage;

  bool get hasUnsavedChanges => note != savedNote;

  bool get hasSaveableChanges =>
      hasUnsavedChanges && !(note.isEmpty && savedNote.isEmpty);

  bool get canSave => hasSaveableChanges && status != NoteStatus.saving;

  bool get isUpdating => status == NoteStatus.saving || hasSaveableChanges;

  bool get isSaved => !hasUnsavedChanges && !savedNote.isEmpty;

  bool get isEmptyNote => note.isEmpty;

  String get statusLabel {
    if (isUpdating) return AppStrings.statusUpdating;
    if (isSaved) return AppStrings.statusSaved;
    return AppStrings.statusEmpty;
  }

  NoteState copyWith({
    NoteStatus? status,
    NoteEntity? note,
    NoteEntity? savedNote,
    bool? showSaveFeedback,
    String? errorMessage,
    bool clearError = false,
  }) {
    return NoteState(
      status: status ?? this.status,
      note: note ?? this.note,
      savedNote: savedNote ?? this.savedNote,
      showSaveFeedback: showSaveFeedback ?? this.showSaveFeedback,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    note,
    savedNote,
    showSaveFeedback,
    errorMessage,
  ];
}
