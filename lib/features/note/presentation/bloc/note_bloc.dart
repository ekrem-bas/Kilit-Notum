import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:kilit_notum/core/constants/editor_constants.dart';
import 'package:kilit_notum/features/note/domain/entities/note_entity.dart';
import 'package:kilit_notum/features/note/domain/entities/todo_item_entity.dart';
import 'package:kilit_notum/features/note/domain/usecases/clear_note_usecase.dart';
import 'package:kilit_notum/features/note/domain/usecases/get_note_usecase.dart';
import 'package:kilit_notum/features/note/domain/usecases/save_note_usecase.dart';
import 'package:kilit_notum/features/note/presentation/bloc/note_event.dart';
import 'package:kilit_notum/features/note/presentation/bloc/note_state.dart';

@injectable
class NoteBloc extends Bloc<NoteEvent, NoteState> {
  NoteBloc(
    this._getNoteUseCase,
    this._saveNoteUseCase,
    this._clearNoteUseCase,
  ) : super(const NoteState()) {
    on<NoteLoaded>(_onLoaded);
    on<NoteTitleChanged>(_onTitleChanged);
    on<NoteBodySegmentsChanged>(_onBodySegmentsChanged);
    on<NoteFontSizeIncreased>(_onFontSizeIncreased);
    on<NoteFontSizeDecreased>(_onFontSizeDecreased);
    on<NoteAlignmentChanged>(_onAlignmentChanged);
    on<NoteReminderTimeChanged>(_onReminderTimeChanged);
    on<NoteTodoAdded>(_onTodoAdded);
    on<NoteTodoToggled>(_onTodoToggled);
    on<NoteTodoTextChanged>(_onTodoTextChanged);
    on<NoteTodoHighlightChanged>(_onTodoHighlightChanged);
    on<NoteTodoDeleted>(_onTodoDeleted);
    on<NoteSaved>(_onSaved);
    on<NoteAutoSaved>(_onAutoSaved);
    on<NoteSaveFeedbackDismissed>(_onSaveFeedbackDismissed);
    on<NoteCleared>(_onCleared);
  }

  final GetNoteUseCase _getNoteUseCase;
  final SaveNoteUseCase _saveNoteUseCase;
  final ClearNoteUseCase _clearNoteUseCase;

  Timer? _feedbackTimer;
  Timer? _autoSaveTimer;
  int _todoCounter = 0;

  Future<void> _onLoaded(
    NoteLoaded event,
    Emitter<NoteState> emit,
  ) async {
    _autoSaveTimer?.cancel();
    emit(state.copyWith(status: NoteStatus.loading, clearError: true));
    try {
      final loaded = await _getNoteUseCase();
      emit(
        state.copyWith(
          status: NoteStatus.loaded,
          note: loaded,
          savedNote: loaded,
          isJustUpdated: false,
          showSaveFeedback: false,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: NoteStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _onTitleChanged(
    NoteTitleChanged event,
    Emitter<NoteState> emit,
  ) {
    _emitEditedNote(state.note.copyWith(title: event.title), emit);
  }

  void _onBodySegmentsChanged(
    NoteBodySegmentsChanged event,
    Emitter<NoteState> emit,
  ) {
    _emitEditedNote(state.note.copyWith(segments: event.segments), emit);
  }

  void _onFontSizeIncreased(
    NoteFontSizeIncreased event,
    Emitter<NoteState> emit,
  ) {
    final nextSize = state.note.fontSize + EditorConstants.fontSizeStep;
    _updateFontSize(nextSize, emit);
  }

  void _onFontSizeDecreased(
    NoteFontSizeDecreased event,
    Emitter<NoteState> emit,
  ) {
    final nextSize = state.note.fontSize - EditorConstants.fontSizeStep;
    _updateFontSize(nextSize, emit);
  }

  void _updateFontSize(double nextSize, Emitter<NoteState> emit) {
    if (state.note.isEmpty && state.savedNote.isEmpty) {
      final updatedEmpty = state.note.copyWith(fontSize: nextSize);
      emit(
        state.copyWith(
          status: NoteStatus.loaded,
          note: updatedEmpty,
          savedNote: updatedEmpty,
          isJustUpdated: false,
          clearError: true,
        ),
      );
      return;
    }
    _emitEditedNote(state.note.copyWith(fontSize: nextSize), emit);
  }

  void _onAlignmentChanged(
    NoteAlignmentChanged event,
    Emitter<NoteState> emit,
  ) {
    _emitEditedNote(state.note.copyWith(alignment: event.alignment), emit);
  }

  void _onReminderTimeChanged(
    NoteReminderTimeChanged event,
    Emitter<NoteState> emit,
  ) {
    final clear =
        event.reminderTime == null || event.reminderTime!.trim().isEmpty;
    _emitEditedNote(
      state.note.copyWith(
        reminderTime: event.reminderTime,
        clearReminderTime: clear,
      ),
      emit,
    );
  }

  void _onTodoAdded(
    NoteTodoAdded event,
    Emitter<NoteState> emit,
  ) {
    final id =
        'todo_${DateTime.now().microsecondsSinceEpoch}_${++_todoCounter}';
    final updatedTodos = [
      ...state.note.todos,
      TodoItemEntity(id: id, text: event.text),
    ];
    _emitEditedNote(state.note.copyWith(todos: updatedTodos), emit);
  }

  void _onTodoToggled(
    NoteTodoToggled event,
    Emitter<NoteState> emit,
  ) {
    final updatedTodos = state.note.todos
        .map(
          (todo) => todo.id == event.todoId
              ? todo.copyWith(isCompleted: !todo.isCompleted)
              : todo,
        )
        .toList(growable: false);
    _emitEditedNote(state.note.copyWith(todos: updatedTodos), emit);
  }

  void _onTodoTextChanged(
    NoteTodoTextChanged event,
    Emitter<NoteState> emit,
  ) {
    final updatedTodos = state.note.todos
        .map(
          (todo) =>
              todo.id == event.todoId ? todo.copyWith(text: event.text) : todo,
        )
        .toList(growable: false);
    _emitEditedNote(state.note.copyWith(todos: updatedTodos), emit);
  }

  void _onTodoHighlightChanged(
    NoteTodoHighlightChanged event,
    Emitter<NoteState> emit,
  ) {
    final updatedTodos = state.note.todos
        .map(
          (todo) => todo.id == event.todoId
              ? todo.copyWith(highlightColor: event.highlightColor)
              : todo,
        )
        .toList(growable: false);
    _emitEditedNote(state.note.copyWith(todos: updatedTodos), emit);
  }

  void _onTodoDeleted(
    NoteTodoDeleted event,
    Emitter<NoteState> emit,
  ) {
    final updatedTodos = state.note.todos
        .where((todo) => todo.id != event.todoId)
        .toList(growable: false);
    _emitEditedNote(state.note.copyWith(todos: updatedTodos), emit);
  }

  Future<void> _onSaved(
    NoteSaved event,
    Emitter<NoteState> emit,
  ) async {
    if (!state.canSave) return;
    _autoSaveTimer?.cancel();
    emit(state.copyWith(status: NoteStatus.saving, clearError: true));
    final noteToSave = state.note.copyWith(updatedAt: DateTime.now());
    try {
      await _saveNoteUseCase(noteToSave);
      _feedbackTimer?.cancel();
      _feedbackTimer = Timer(
        EditorConstants.saveFeedbackDuration,
        () {
          if (!isClosed) {
            add(const NoteSaveFeedbackDismissed());
          }
        },
      );
      emit(
        state.copyWith(
          status: NoteStatus.loaded,
          note: noteToSave,
          savedNote: noteToSave,
          showSaveFeedback: true,
          isJustUpdated: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: NoteStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onAutoSaved(
    NoteAutoSaved event,
    Emitter<NoteState> emit,
  ) async {
    if (!state.canSave) return;
    final noteToSave = state.note.copyWith(updatedAt: DateTime.now());
    try {
      await _saveNoteUseCase(noteToSave);
      emit(
        state.copyWith(
          status: NoteStatus.loaded,
          note: noteToSave,
          savedNote: noteToSave,
          showSaveFeedback: false,
          isJustUpdated: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: NoteStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _onSaveFeedbackDismissed(
    NoteSaveFeedbackDismissed event,
    Emitter<NoteState> emit,
  ) {
    emit(state.copyWith(showSaveFeedback: false));
  }

  Future<void> _onCleared(
    NoteCleared event,
    Emitter<NoteState> emit,
  ) async {
    _autoSaveTimer?.cancel();
    _feedbackTimer?.cancel();
    emit(state.copyWith(status: NoteStatus.saving, clearError: true));
    try {
      final nextFontSize = event.preservedFontSize ?? state.note.fontSize;
      await _clearNoteUseCase(preservedFontSize: nextFontSize);
      final preserved = NoteEntity(fontSize: nextFontSize);
      emit(
        state.copyWith(
          status: NoteStatus.loaded,
          note: preserved,
          savedNote: preserved,
          showSaveFeedback: false,
          isJustUpdated: false,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: NoteStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _emitEditedNote(NoteEntity updatedNote, Emitter<NoteState> emit) {
    emit(
      state.copyWith(
        status: NoteStatus.loaded,
        note: updatedNote,
        isJustUpdated: false,
        clearError: true,
      ),
    );
    _autoSaveTimer?.cancel();
    if (updatedNote != state.savedNote &&
        !(updatedNote.isEmpty && state.savedNote.isEmpty)) {
      _autoSaveTimer = Timer(
        EditorConstants.autoSaveDebounce,
        () {
          if (!isClosed) {
            add(const NoteAutoSaved());
          }
        },
      );
    }
  }

  @override
  Future<void> close() {
    _autoSaveTimer?.cancel();
    _feedbackTimer?.cancel();
    return super.close();
  }
}
