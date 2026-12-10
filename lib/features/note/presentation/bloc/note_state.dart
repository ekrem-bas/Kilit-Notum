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
    this.isJustUpdated = false,
    this.errorMessage,
  });

  final NoteStatus status;
  final NoteEntity note;
  final NoteEntity savedNote;
  final bool showSaveFeedback;
  final bool isJustUpdated;
  final String? errorMessage;

  bool get hasUnsavedChanges => note != savedNote;

  bool get canSave =>
      hasUnsavedChanges &&
      !(note.isEmpty && savedNote.isEmpty) &&
      status != NoteStatus.saving;

  bool get isSaved => !hasUnsavedChanges && !savedNote.isEmpty;

  bool get isEmptyNote => note.isEmpty;

  String get statusLabel {
    if (isJustUpdated) return AppStrings.statusJustUpdated;
    if (savedNote.isEmpty) return AppStrings.statusEmpty;
    return AppStrings.statusLive;
  }

  NoteState copyWith({
    NoteStatus? status,
    NoteEntity? note,
    NoteEntity? savedNote,
    bool? showSaveFeedback,
    bool? isJustUpdated,
    String? errorMessage,
    bool clearError = false,
  }) {
    return NoteState(
      status: status ?? this.status,
      note: note ?? this.note,
      savedNote: savedNote ?? this.savedNote,
      showSaveFeedback: showSaveFeedback ?? this.showSaveFeedback,
      isJustUpdated: isJustUpdated ?? this.isJustUpdated,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    note,
    savedNote,
    showSaveFeedback,
    isJustUpdated,
    errorMessage,
  ];
}
