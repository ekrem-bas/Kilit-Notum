import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kilit_notum/core/constants/app_strings.dart';
import 'package:kilit_notum/core/constants/editor_constants.dart';
import 'package:kilit_notum/features/note/domain/entities/note_entity.dart';
import 'package:kilit_notum/features/note/domain/entities/note_text_alignment.dart';
import 'package:kilit_notum/features/note/domain/entities/styled_segment_entity.dart';
import 'package:kilit_notum/features/note/domain/usecases/clear_note_usecase.dart';
import 'package:kilit_notum/features/note/domain/usecases/get_note_usecase.dart';
import 'package:kilit_notum/features/note/domain/usecases/save_note_usecase.dart';
import 'package:kilit_notum/features/note/presentation/bloc/note_bloc.dart';
import 'package:kilit_notum/features/note/presentation/bloc/note_event.dart';
import 'package:kilit_notum/features/note/presentation/bloc/note_state.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetNoteUseCase extends Mock implements GetNoteUseCase {}

class _MockSaveNoteUseCase extends Mock implements SaveNoteUseCase {}

class _MockClearNoteUseCase extends Mock implements ClearNoteUseCase {}

void main() {
  late _MockGetNoteUseCase getNoteUseCase;
  late _MockSaveNoteUseCase saveNoteUseCase;
  late _MockClearNoteUseCase clearNoteUseCase;

  setUpAll(() {
    registerFallbackValue(NoteEntity.empty);
  });

  setUp(() {
    getNoteUseCase = _MockGetNoteUseCase();
    saveNoteUseCase = _MockSaveNoteUseCase();
    clearNoteUseCase = _MockClearNoteUseCase();
    when(() => saveNoteUseCase(any())).thenAnswer((_) async {});
    when(
      () =>
          clearNoteUseCase(preservedFontSize: any(named: 'preservedFontSize')),
    ).thenAnswer((_) async {});
  });

  NoteBloc buildBloc() => NoteBloc(
    getNoteUseCase,
    saveNoteUseCase,
    clearNoteUseCase,
  );

  group('NoteBloc', () {
    const sampleNote = NoteEntity(
      title: 'Akşam Planı',
      segments: [StyledSegmentEntity(text: 'Eczaneye uğra')],
      fontSize: 17,
    );

    blocTest<NoteBloc, NoteState>(
      'emits [loading, loaded] on NoteLoaded',
      build: () {
        when(() => getNoteUseCase()).thenAnswer((_) async => sampleNote);
        return buildBloc();
      },
      act: (bloc) => bloc.add(const NoteLoaded()),
      expect: () => const [
        NoteState(status: NoteStatus.loading),
        NoteState(
          status: NoteStatus.loaded,
          note: sampleNote,
          savedNote: sampleNote,
        ),
      ],
    );

    blocTest<NoteBloc, NoteState>(
      'tracks unsaved changes on title, alignment, fontSize, and reminder edits',
      build: buildBloc,
      act: (bloc) {
        bloc
          ..add(const NoteTitleChanged('Yeni Başlık'))
          ..add(const NoteAlignmentChanged(NoteTextAlignment.center))
          ..add(const NoteFontSizeIncreased())
          ..add(const NoteFontSizeIncreased())
          ..add(const NoteFontSizeDecreased())
          ..add(const NoteReminderTimeChanged('19:30'));
      },
      verify: (bloc) {
        expect(bloc.state.note.title, 'Yeni Başlık');
        expect(bloc.state.note.alignment, NoteTextAlignment.center);
        expect(
          bloc.state.note.fontSize,
          EditorConstants.defaultFontSize + EditorConstants.fontSizeStep,
        );
        expect(bloc.state.note.reminderTime, '19:30');
        expect(bloc.state.hasUnsavedChanges, isTrue);
      },
    );

    blocTest<NoteBloc, NoteState>(
      'adds, toggles, updates, and highlights todo items',
      build: buildBloc,
      act: (bloc) async {
        bloc.add(const NoteTodoAdded(text: 'Ekmek al'));
        await Future<void>.delayed(Duration.zero);
        final id = bloc.state.note.todos.first.id;
        bloc
          ..add(NoteTodoToggled(id))
          ..add(NoteTodoTextChanged(todoId: id, text: 'Tam buğday ekmek'))
          ..add(
            NoteTodoHighlightChanged(
              todoId: id,
              highlightColor: NoteHighlightColor.amber,
            ),
          );
      },
      verify: (bloc) {
        expect(bloc.state.note.todos, hasLength(1));
        final todo = bloc.state.note.todos.first;
        expect(todo.text, 'Tam buğday ekmek');
        expect(todo.isCompleted, isTrue);
        expect(todo.highlightColor, NoteHighlightColor.amber);
      },
    );

    blocTest<NoteBloc, NoteState>(
      'deletes todo item by id',
      build: buildBloc,
      act: (bloc) async {
        bloc.add(const NoteTodoAdded(text: 'Silinecek madde'));
        await Future<void>.delayed(Duration.zero);
        final id = bloc.state.note.todos.first.id;
        bloc.add(NoteTodoDeleted(id));
      },
      verify: (bloc) {
        expect(bloc.state.note.todos, isEmpty);
      },
    );

    blocTest<NoteBloc, NoteState>(
      'persists note on NoteSaved and resets showSaveFeedback on dismissal',
      build: buildBloc,
      act: (bloc) {
        bloc
          ..add(const NoteTitleChanged('Kayıtlı Not'))
          ..add(const NoteSaved())
          ..add(const NoteSaveFeedbackDismissed());
      },
      verify: (bloc) {
        expect(bloc.state.hasUnsavedChanges, isFalse);
        expect(bloc.state.savedNote.title, 'Kayıtlı Not');
        expect(bloc.state.isSaved, isTrue);
        expect(bloc.state.statusLabel, AppStrings.statusSaved);
        expect(bloc.state.showSaveFeedback, isFalse);
        verify(() => saveNoteUseCase(any())).called(1);
      },
    );

    blocTest<NoteBloc, NoteState>(
      'debounces rapid edits and auto-saves once after inactivity',
      build: buildBloc,
      act: (bloc) {
        bloc
          ..add(const NoteTitleChanged('İlk'))
          ..add(const NoteTitleChanged('İlk İki'));
      },
      wait:
          EditorConstants.autoSaveDebounce + const Duration(milliseconds: 100),
      verify: (bloc) {
        expect(bloc.state.hasUnsavedChanges, isFalse);
        expect(bloc.state.savedNote.title, 'İlk İki');
        expect(bloc.state.isSaved, isTrue);
        expect(bloc.state.statusLabel, AppStrings.statusSaved);
        expect(bloc.state.showSaveFeedback, isFalse);
        verify(() => saveNoteUseCase(any())).called(1);
      },
    );

    blocTest<NoteBloc, NoteState>(
      'clears note and resets state on NoteCleared',
      build: buildBloc,
      act: (bloc) {
        bloc
          ..add(const NoteTitleChanged('Silinecek'))
          ..add(const NoteCleared());
      },
      verify: (bloc) {
        expect(bloc.state.note, NoteEntity.empty);
        expect(bloc.state.savedNote, NoteEntity.empty);
        expect(bloc.state.hasUnsavedChanges, isFalse);
        verify(
          () => clearNoteUseCase(
            preservedFontSize: any(named: 'preservedFontSize'),
          ),
        ).called(1);
      },
    );

    blocTest<NoteBloc, NoteState>(
      'does not enable canSave or auto-save when font size or alignment changes on empty note',
      build: buildBloc,
      act: (bloc) {
        bloc
          ..add(const NoteFontSizeIncreased())
          ..add(const NoteAlignmentChanged(NoteTextAlignment.center));
      },
      wait: EditorConstants.autoSaveDebounce + const Duration(milliseconds: 50),
      verify: (bloc) {
        expect(bloc.state.canSave, isFalse);
        expect(bloc.state.hasUnsavedChanges, isFalse);
        expect(bloc.state.statusLabel, AppStrings.statusEmpty);
        expect(
          bloc.state.note.fontSize,
          EditorConstants.defaultFontSize + EditorConstants.fontSizeStep,
        );
        expect(bloc.state.note.alignment, NoteTextAlignment.center);
        verifyNever(() => saveNoteUseCase(any()));
      },
    );

    blocTest<NoteBloc, NoteState>(
      'reports updating status while editing and saved status after reload',
      build: () {
        when(() => getNoteUseCase()).thenAnswer((_) async => sampleNote);
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(const NoteLoaded());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const NoteTitleChanged('Güncel Başlık'));
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.statusLabel, AppStrings.statusUpdating);
        bloc.add(const NoteSaved());
        await Future<void>.delayed(Duration.zero);
        // Simulate app resume reload with identical persisted note
        when(
          () => getNoteUseCase(),
        ).thenAnswer((_) async => bloc.state.savedNote);
        bloc.add(const NoteLoaded());
      },
      verify: (bloc) {
        expect(bloc.state.isSaved, isTrue);
        expect(bloc.state.statusLabel, AppStrings.statusSaved);
      },
    );

    blocTest<NoteBloc, NoteState>(
      'preserves font size when clearing a non-empty note',
      build: buildBloc,
      act: (bloc) {
        bloc
          ..add(const NoteTitleChanged('Başlık'))
          ..add(const NoteFontSizeIncreased())
          ..add(const NoteCleared());
      },
      verify: (bloc) {
        expect(bloc.state.note.isEmpty, isTrue);
        expect(
          bloc.state.note.fontSize,
          EditorConstants.defaultFontSize + EditorConstants.fontSizeStep,
        );
      },
    );
  });
}
