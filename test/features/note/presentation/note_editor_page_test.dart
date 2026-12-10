import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kilit_notum/core/constants/app_strings.dart';
import 'package:kilit_notum/core/constants/editor_constants.dart';
import 'package:kilit_notum/core/theme/app_theme.dart';
import 'package:kilit_notum/features/note/domain/entities/note_entity.dart';
import 'package:kilit_notum/features/note/domain/usecases/clear_note_usecase.dart';
import 'package:kilit_notum/features/note/domain/usecases/get_note_usecase.dart';
import 'package:kilit_notum/features/note/domain/usecases/save_note_usecase.dart';
import 'package:kilit_notum/features/note/presentation/bloc/note_bloc.dart';
import 'package:kilit_notum/features/note/presentation/bloc/note_event.dart';
import 'package:kilit_notum/features/note/presentation/pages/note_editor_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetNoteUseCase extends Mock implements GetNoteUseCase {}

class _MockSaveNoteUseCase extends Mock implements SaveNoteUseCase {}

class _MockClearNoteUseCase extends Mock implements ClearNoteUseCase {}

void main() {
  late _MockGetNoteUseCase getNoteUseCase;
  late _MockSaveNoteUseCase saveNoteUseCase;
  late _MockClearNoteUseCase clearNoteUseCase;

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    registerFallbackValue(NoteEntity.empty);
  });

  setUp(() {
    getNoteUseCase = _MockGetNoteUseCase();
    saveNoteUseCase = _MockSaveNoteUseCase();
    clearNoteUseCase = _MockClearNoteUseCase();

    when(() => getNoteUseCase()).thenAnswer((_) async => NoteEntity.empty);
    when(() => saveNoteUseCase(any())).thenAnswer((_) async {});
    when(
      () =>
          clearNoteUseCase(preservedFontSize: any(named: 'preservedFontSize')),
    ).thenAnswer((_) async {});
  });

  Widget buildTestablePage({ThemeData? theme}) {
    return BlocProvider<NoteBloc>(
      create: (_) => NoteBloc(
        getNoteUseCase,
        saveNoteUseCase,
        clearNoteUseCase,
      )..add(const NoteLoaded()),
      child: MaterialApp(
        theme: theme ?? AppTheme.light,
        home: const NoteEditorPage(),
      ),
    );
  }

  testWidgets(
    'renders empty state with 16px badge and disabled save button initially',
    (tester) async {
      await tester.pumpWidget(buildTestablePage());
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.emptyStateTitle), findsOneWidget);
      expect(find.text(AppStrings.startWithTodo), findsOneWidget);
      expect(find.text('16px'), findsOneWidget);

      final saveButton = tester.widget<FilledButton>(
        find.ancestor(
          of: find.text(AppStrings.save),
          matching: find.byType(FilledButton),
        ),
      );
      expect(saveButton.onPressed, isNull);
    },
  );

  testWidgets(
    'tapping Start With To-Do inserts inline checkbox, hides empty card, and enables Save',
    (tester) async {
      await tester.pumpWidget(buildTestablePage());
      await tester.pumpAndSettle();

      final startTodoBtn = find.text(AppStrings.startWithTodo);
      await tester.ensureVisible(startTodoBtn);
      await tester.pumpAndSettle();
      await tester.tap(startTodoBtn);
      await tester.pump();

      expect(find.text(AppStrings.emptyStateTitle), findsNothing);
      final bodyField = tester.widget<TextField>(
        find.widgetWithText(TextField, AppStrings.bodyHint),
      );
      expect(bodyField.controller?.text, '☐ ');

      final saveButton = tester.widget<FilledButton>(
        find.ancestor(
          of: find.text(AppStrings.save),
          matching: find.byType(FilledButton),
        ),
      );
      expect(saveButton.onPressed, isNotNull);
    },
  );

  testWidgets(
    'tapping clear note button clears title/body and calls ClearNoteUseCase',
    (tester) async {
      await tester.pumpWidget(buildTestablePage());
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, AppStrings.titleHint),
        'Silinecek Başlık',
      );
      await tester.enterText(
        find.widgetWithText(TextField, AppStrings.bodyHint),
        'Silinecek Gövde',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip(AppStrings.clearNote));
      await tester.pumpAndSettle();

      verify(
        () => clearNoteUseCase(
          preservedFontSize: any(named: 'preservedFontSize'),
        ),
      ).called(1);
      expect(find.text(AppStrings.emptyStateTitle), findsOneWidget);
      expect(find.text('Silinecek Başlık'), findsNothing);
      expect(find.text('Silinecek Gövde'), findsNothing);
    },
  );

  testWidgets(
    'edits title/body, increases font size, and saves with feedback toast',
    (tester) async {
      await tester.pumpWidget(buildTestablePage());
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, AppStrings.titleHint),
        'Akşam Planı',
      );
      await tester.enterText(
        find.widgetWithText(TextField, AppStrings.bodyHint),
        'Fırından ekmek al',
      );
      await tester.tap(find.byTooltip(AppStrings.increaseFont));
      await tester.pump();

      expect(find.text('18px'), findsOneWidget);

      await tester.tap(find.text(AppStrings.save));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      verify(() => saveNoteUseCase(any())).called(1);
      expect(find.text(AppStrings.saved), findsOneWidget);
      expect(find.text(AppStrings.saveToastMessage), findsOneWidget);

      await tester.pump(const Duration(seconds: 3));
      expect(find.text(AppStrings.saved), findsOneWidget);
    },
  );

  testWidgets(
    'submitting title moves focus directly to body field and keeps title single-line',
    (tester) async {
      await tester.pumpWidget(buildTestablePage());
      await tester.pumpAndSettle();

      final titleFinder = find.widgetWithText(TextField, AppStrings.titleHint);
      final bodyFinder = find.widgetWithText(TextField, AppStrings.bodyHint);

      final titleField = tester.widget<TextField>(titleFinder);
      expect(titleField.maxLines, 1);

      await tester.showKeyboard(titleFinder);
      await tester.enterText(titleFinder, 'Başlık');
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();

      final bodyField = tester.widget<TextField>(bodyFinder);
      expect(bodyField.focusNode?.hasFocus, isTrue);
    },
  );

  testWidgets(
    'renders enlarged meta row without overflow on narrow 360px screen with reminder and clear button',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      when(() => getNoteUseCase()).thenAnswer(
        (_) async => NoteEntity.empty.copyWith(
          title: 'Test Notu',
          reminderTime: '19:30',
        ),
      );

      await tester.pumpWidget(buildTestablePage());
      await tester.pumpAndSettle();

      expect(find.text('19:30'), findsOneWidget);
      expect(find.text('16px'), findsOneWidget);
      expect(find.byTooltip(AppStrings.clearNote), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'shows dismissKeyboard button when keyboard is open and unfocuses on tap',
    (tester) async {
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);

      await tester.pumpWidget(buildTestablePage());
      await tester.pumpAndSettle();

      final bodyFinder = find.widgetWithText(TextField, AppStrings.bodyHint);
      await tester.tap(bodyFinder);
      await tester.pumpAndSettle();

      expect(
        tester.widget<TextField>(bodyFinder).focusNode?.hasFocus,
        isTrue,
      );

      final dismissBtn = find.byTooltip(AppStrings.dismissKeyboard);
      expect(dismissBtn, findsOneWidget);

      await tester.tap(dismissBtn);
      await tester.pumpAndSettle();

      expect(
        tester.widget<TextField>(bodyFinder).focusNode?.hasFocus,
        isFalse,
      );
    },
  );

  testWidgets(
    'automatically saves note after typing inactivity without showing toast',
    (tester) async {
      await tester.pumpWidget(buildTestablePage());
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, AppStrings.titleHint),
        'Otomatik Kayıt',
      );
      await tester.pump();

      verifyNever(() => saveNoteUseCase(any()));

      await tester.pump(
        EditorConstants.autoSaveDebounce + const Duration(milliseconds: 50),
      );
      await tester.pumpAndSettle();

      verify(() => saveNoteUseCase(any())).called(1);

      final toastOpacity = tester.widget<AnimatedOpacity>(
        find.ancestor(
          of: find.text(AppStrings.saveToastMessage),
          matching: find.byType(AnimatedOpacity),
        ),
      );
      expect(toastOpacity.opacity, 0.0);
      expect(find.text(AppStrings.saved), findsOneWidget);
      final saveButton = tester.widget<FilledButton>(
        find.ancestor(
          of: find.text(AppStrings.saved),
          matching: find.byType(FilledButton),
        ),
      );
      expect(saveButton.onPressed, isNull);

      await tester.enterText(
        find.widgetWithText(TextField, AppStrings.titleHint),
        'Otomatik Kayıt 2',
      );
      await tester.pump();
      expect(find.text(AppStrings.save), findsOneWidget);
    },
  );

  testWidgets(
    'preserves cursor position in middle of multiline body when auto-save runs',
    (tester) async {
      await tester.pumpWidget(buildTestablePage());
      await tester.pumpAndSettle();

      final bodyFinder = find.widgetWithText(TextField, AppStrings.bodyHint);
      await tester.tap(bodyFinder);
      await tester.enterText(
        bodyFinder,
        'Birinci satır\nİkinci satır\nÜçüncü satır\nDördüncü satır',
      );
      await tester.pump();

      final bodyField = tester.widget<TextField>(bodyFinder);
      final controller = bodyField.controller!;
      // 2. satırın ortasına imleci yerleştir.
      const middleOffset = 20;
      controller.selection = const TextSelection.collapsed(
        offset: middleOffset,
      );
      await tester.pump();

      await tester.pump(
        EditorConstants.autoSaveDebounce + const Duration(milliseconds: 50),
      );
      await tester.pumpAndSettle();

      verify(() => saveNoteUseCase(any())).called(1);
      expect(
        controller.selection,
        const TextSelection.collapsed(offset: middleOffset),
      );
    },
  );

  testWidgets(
    'does not enable save or auto-save when changing font size or alignment on empty note',
    (tester) async {
      await tester.pumpWidget(buildTestablePage());
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip(AppStrings.increaseFont));
      await tester.pump();
      expect(find.text('18px'), findsOneWidget);

      await tester.tap(find.byTooltip(AppStrings.alignCenter));
      await tester.pump();

      final saveButton = tester.widget<FilledButton>(
        find.ancestor(
          of: find.text(AppStrings.save),
          matching: find.byType(FilledButton),
        ),
      );
      expect(saveButton.onPressed, isNull);

      await tester.pump(
        EditorConstants.autoSaveDebounce + const Duration(milliseconds: 100),
      );
      verifyNever(() => saveNoteUseCase(any()));
    },
  );

  testWidgets(
    'preserves font size badge after tapping clear note button',
    (tester) async {
      await tester.pumpWidget(buildTestablePage());
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip(AppStrings.increaseFont));
      await tester.pump();
      expect(find.text('18px'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, AppStrings.bodyHint),
        'Silinecek metin',
      );
      await tester.pump();

      await tester.tap(find.byTooltip(AppStrings.clearNote));
      await tester.pumpAndSettle();

      expect(find.text('18px'), findsOneWidget);
      expect(find.text('16px'), findsNothing);
    },
  );

  testWidgets('renders cleanly in dark theme without overflow', (tester) async {
    await tester.pumpWidget(buildTestablePage(theme: AppTheme.dark));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.appName), findsOneWidget);
    expect(find.text(AppStrings.emptyStateTitle), findsOneWidget);
  });

  testWidgets(
    'shows updating status while editing and keeps saved status after app resume',
    (tester) async {
      await tester.pumpWidget(buildTestablePage());
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.statusEmpty), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, AppStrings.titleHint),
        'Yeni Not',
      );
      await tester.pump();
      expect(find.text(AppStrings.statusUpdating), findsOneWidget);

      await tester.pump(
        EditorConstants.autoSaveDebounce + const Duration(milliseconds: 50),
      );
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.statusSaved), findsOneWidget);

      // Simulate pulling down system brightness panel (inactive -> resumed)
      when(() => getNoteUseCase()).thenAnswer(
        (_) async => NoteEntity.empty.copyWith(title: 'Yeni Not'),
      );
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.statusSaved), findsOneWidget);
      expect(find.text(AppStrings.statusUpdating), findsNothing);
    },
  );
}
