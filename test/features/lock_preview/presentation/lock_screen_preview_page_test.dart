import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kilit_notum/core/constants/app_strings.dart';
import 'package:kilit_notum/core/theme/app_theme.dart';
import 'package:kilit_notum/features/lock_preview/presentation/pages/lock_screen_preview_page.dart';
import 'package:kilit_notum/features/note/domain/entities/note_entity.dart';
import 'package:kilit_notum/features/note/domain/entities/styled_segment_entity.dart';
import 'package:kilit_notum/features/note/domain/entities/todo_item_entity.dart';
import 'package:kilit_notum/features/note/domain/usecases/clear_note_usecase.dart';
import 'package:kilit_notum/features/note/domain/usecases/get_note_usecase.dart';
import 'package:kilit_notum/features/note/domain/usecases/save_note_usecase.dart';
import 'package:kilit_notum/features/note/presentation/bloc/note_bloc.dart';
import 'package:kilit_notum/features/note/presentation/bloc/note_event.dart';
import 'package:kilit_notum/features/settings/domain/entities/widget_settings_entity.dart';
import 'package:kilit_notum/features/settings/domain/usecases/get_settings_usecase.dart';
import 'package:kilit_notum/features/settings/domain/usecases/save_settings_usecase.dart';
import 'package:kilit_notum/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:kilit_notum/features/settings/presentation/bloc/settings_event.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetSettingsUseCase extends Mock implements GetSettingsUseCase {}

class _MockSaveSettingsUseCase extends Mock implements SaveSettingsUseCase {}

class _MockGetNoteUseCase extends Mock implements GetNoteUseCase {}

class _MockSaveNoteUseCase extends Mock implements SaveNoteUseCase {}

class _MockClearNoteUseCase extends Mock implements ClearNoteUseCase {}

void main() {
  late _MockGetSettingsUseCase getSettingsUseCase;
  late _MockSaveSettingsUseCase saveSettingsUseCase;
  late _MockGetNoteUseCase getNoteUseCase;
  late _MockSaveNoteUseCase saveNoteUseCase;
  late _MockClearNoteUseCase clearNoteUseCase;

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    registerFallbackValue(WidgetSettingsEntity.defaults);
    registerFallbackValue(NoteEntity.empty);
  });

  setUp(() {
    getSettingsUseCase = _MockGetSettingsUseCase();
    saveSettingsUseCase = _MockSaveSettingsUseCase();
    getNoteUseCase = _MockGetNoteUseCase();
    saveNoteUseCase = _MockSaveNoteUseCase();
    clearNoteUseCase = _MockClearNoteUseCase();

    when(() => saveSettingsUseCase(any())).thenAnswer((_) async {});
    when(() => saveNoteUseCase(any())).thenAnswer((_) async {});
    when(
      () =>
          clearNoteUseCase(preservedFontSize: any(named: 'preservedFontSize')),
    ).thenAnswer((_) async {});
    when(() => getNoteUseCase()).thenAnswer(
      (_) async => const NoteEntity(
        title: 'Akşam Planı',
        segments: [StyledSegmentEntity(text: 'Fırından ekmek al')],
        todos: [
          TodoItemEntity(id: '1', text: 'Reçeteyi al', isCompleted: false),
          TodoItemEntity(id: '2', text: 'Faturayı öde', isCompleted: true),
        ],
        reminderTime: '19:30',
      ),
    );
  });

  Widget buildTestablePage({
    WidgetSettingsEntity settings = WidgetSettingsEntity.defaults,
    ThemeData? theme,
  }) {
    when(() => getSettingsUseCase()).thenAnswer((_) async => settings);
    final settingsBloc = SettingsBloc(getSettingsUseCase, saveSettingsUseCase)
      ..add(const SettingsLoaded());
    final noteBloc = NoteBloc(
      getNoteUseCase,
      saveNoteUseCase,
      clearNoteUseCase,
    )..add(const NoteLoaded());

    return MultiBlocProvider(
      providers: [
        BlocProvider<SettingsBloc>.value(value: settingsBloc),
        BlocProvider<NoteBloc>.value(value: noteBloc),
      ],
      child: MaterialApp(
        theme: theme ?? AppTheme.light,
        home: const LockScreenPreviewPage(),
      ),
    );
  }

  testWidgets(
    'displays note title, todos, reminder badge, and toggles transparency',
    (tester) async {
      await tester.pumpWidget(buildTestablePage());
      await tester.pumpAndSettle();

      expect(find.text('Akşam Planı'), findsOneWidget);
      expect(find.text('Reçeteyi al'), findsOneWidget);
      expect(find.text('Faturayı öde'), findsOneWidget);
      expect(find.text('19:30'), findsOneWidget);
      expect(find.text(AppStrings.transparentOn), findsOneWidget);

      await tester.tap(find.text(AppStrings.transparentOn));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.transparentOff), findsOneWidget);
    },
  );

  testWidgets(
    'respects showCompletedTodos: false and showTimeBadge: false',
    (tester) async {
      await tester.pumpWidget(
        buildTestablePage(
          settings: const WidgetSettingsEntity(
            showCompletedTodos: false,
            showTimeBadge: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Reçeteyi al'), findsOneWidget);
      expect(find.text('Faturayı öde'), findsNothing);
      expect(find.text('19:30'), findsNothing);
    },
  );

  testWidgets(
    'hides completed inline checkbox lines when showCompletedTodos is false',
    (tester) async {
      when(() => getNoteUseCase()).thenAnswer(
        (_) async => const NoteEntity(
          title: 'Alışveriş',
          segments: [
            StyledSegmentEntity(text: '☐ Ekmek al\n☑ Süt al'),
          ],
        ),
      );

      await tester.pumpWidget(
        buildTestablePage(
          settings: const WidgetSettingsEntity(showCompletedTodos: false),
        ),
      );
      await tester.pumpAndSettle();

      final richTexts = tester.widgetList<RichText>(find.byType(RichText));
      final rendered = richTexts.map((r) => r.text.toPlainText()).join(' ');
      expect(rendered, contains('Ekmek al'));
      expect(rendered, isNot(contains('Süt al')));
      expect(
        find.byIcon(Icons.radio_button_unchecked_rounded),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.check_circle_rounded), findsNothing);
    },
  );
}
