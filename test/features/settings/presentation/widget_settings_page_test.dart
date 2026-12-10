import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kilit_notum/core/constants/app_strings.dart';
import 'package:kilit_notum/core/theme/app_theme.dart';
import 'package:kilit_notum/features/note/domain/entities/note_entity.dart';
import 'package:kilit_notum/features/note/domain/entities/styled_segment_entity.dart';
import 'package:kilit_notum/features/note/domain/usecases/clear_note_usecase.dart';
import 'package:kilit_notum/features/note/domain/usecases/get_note_usecase.dart';
import 'package:kilit_notum/features/note/domain/usecases/save_note_usecase.dart';
import 'package:kilit_notum/features/note/presentation/bloc/note_bloc.dart';
import 'package:kilit_notum/features/note/presentation/bloc/note_event.dart';
import 'package:kilit_notum/features/settings/domain/entities/app_theme_preference.dart';
import 'package:kilit_notum/features/settings/domain/entities/widget_settings_entity.dart';
import 'package:kilit_notum/features/settings/domain/usecases/get_settings_usecase.dart';
import 'package:kilit_notum/features/settings/domain/usecases/save_settings_usecase.dart';
import 'package:kilit_notum/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:kilit_notum/features/settings/presentation/bloc/settings_event.dart';
import 'package:kilit_notum/features/settings/presentation/pages/widget_settings_page.dart';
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

    when(() => getSettingsUseCase())
        .thenAnswer((_) async => WidgetSettingsEntity.defaults);
    when(() => saveSettingsUseCase(any())).thenAnswer((_) async {});
    when(() => getNoteUseCase()).thenAnswer(
      (_) async => const NoteEntity(
        title: 'Akşam Planı',
        segments: [StyledSegmentEntity(text: 'Eczaneye uğra')],
      ),
    );
    when(() => saveNoteUseCase(any())).thenAnswer((_) async {});
    when(
      () =>
          clearNoteUseCase(preservedFontSize: any(named: 'preservedFontSize')),
    ).thenAnswer((_) async {});
  });

  Widget buildTestablePage({ThemeData? theme}) {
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
        home: const WidgetSettingsPage(),
      ),
    );
  }

  testWidgets(
    'renders live preview, %40 opacity, appearance, content, and theme options',
    (tester) async {
      await tester.pumpWidget(buildTestablePage());
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.widgetSettingsTitle), findsOneWidget);
      expect(find.text('Akşam Planı'), findsOneWidget);
      expect(find.text('%40'), findsOneWidget);
      expect(find.text(AppStrings.transparentBackgroundTitle), findsOneWidget);
      expect(find.text(AppStrings.showCompletedTodosTitle), findsOneWidget);
      expect(find.text(AppStrings.themeSystem), findsOneWidget);
      expect(find.text(AppStrings.themeLight), findsOneWidget);
      expect(find.text(AppStrings.themeDark), findsOneWidget);
    },
  );

  testWidgets(
    'persists theme immediately and persists draft when Uygula is tapped',
    (tester) async {
      await tester.pumpWidget(buildTestablePage());
      await tester.pumpAndSettle();

      final darkOption = find.text(AppStrings.themeDark);
      await tester.ensureVisible(darkOption);
      await tester.tap(darkOption);
      await tester.pumpAndSettle();

      verify(
        () => saveSettingsUseCase(
          WidgetSettingsEntity.defaults.copyWith(
            themePreference: AppThemePreference.dark,
          ),
        ),
      ).called(1);

      await tester.tap(find.text(AppStrings.apply));
      await tester.pumpAndSettle();

      verify(() => saveSettingsUseCase(any())).called(1);
    },
  );

  testWidgets('renders cleanly in dark theme without overflow', (tester) async {
    await tester.pumpWidget(buildTestablePage(theme: AppTheme.dark));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.widgetSettingsTitle), findsOneWidget);
  });

  testWidgets(
    'disables and mutes opacity slider when transparent background is off',
    (tester) async {
      await tester.pumpWidget(buildTestablePage());
      await tester.pumpAndSettle();

      final transparentTile = find.text(AppStrings.transparentBackgroundTitle);
      await tester.ensureVisible(transparentTile);
      await tester.tap(transparentTile);
      await tester.pumpAndSettle();

      final animatedOpacities = tester
          .widgetList<AnimatedOpacity>(find.byType(AnimatedOpacity))
          .where((w) => w.opacity == 0.42)
          .toList();
      expect(animatedOpacities, hasLength(1));

      final ignorePointer = tester.widget<IgnorePointer>(
        find
            .ancestor(
              of: find.byType(Slider),
              matching: find.byType(IgnorePointer),
            )
            .first,
      );
      expect(ignorePointer.ignoring, isTrue);
    },
  );
}
