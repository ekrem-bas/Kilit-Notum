import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kilit_not/features/settings/domain/entities/app_theme_preference.dart';
import 'package:kilit_not/features/settings/domain/entities/widget_settings_entity.dart';
import 'package:kilit_not/features/settings/domain/usecases/get_settings_usecase.dart';
import 'package:kilit_not/features/settings/domain/usecases/save_settings_usecase.dart';
import 'package:kilit_not/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:kilit_not/features/settings/presentation/bloc/settings_event.dart';
import 'package:kilit_not/features/settings/presentation/bloc/settings_state.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetSettingsUseCase extends Mock implements GetSettingsUseCase {}

class _MockSaveSettingsUseCase extends Mock implements SaveSettingsUseCase {}

void main() {
  late _MockGetSettingsUseCase getSettingsUseCase;
  late _MockSaveSettingsUseCase saveSettingsUseCase;

  setUpAll(() {
    registerFallbackValue(WidgetSettingsEntity.defaults);
  });

  setUp(() {
    getSettingsUseCase = _MockGetSettingsUseCase();
    saveSettingsUseCase = _MockSaveSettingsUseCase();
    when(() => saveSettingsUseCase(any())).thenAnswer((_) async {});
  });

  SettingsBloc buildBloc() => SettingsBloc(
        getSettingsUseCase,
        saveSettingsUseCase,
      );

  group('SettingsBloc', () {
    const initialLoaded = WidgetSettingsEntity(
      backgroundOpacity: 0.50,
      themePreference: AppThemePreference.light,
    );

    blocTest<SettingsBloc, SettingsState>(
      'emits [loading, loaded] when SettingsLoaded succeeds',
      build: () {
        when(() => getSettingsUseCase())
            .thenAnswer((_) async => initialLoaded);
        return buildBloc();
      },
      act: (bloc) => bloc.add(const SettingsLoaded()),
      expect: () => const [
        SettingsState(status: SettingsStatus.loading),
        SettingsState(
          status: SettingsStatus.loaded,
          settings: initialLoaded,
          draftSettings: initialLoaded,
        ),
      ],
    );

    blocTest<SettingsBloc, SettingsState>(
      'updates draftSettings without mutating persisted settings until applied',
      build: buildBloc,
      act: (bloc) {
        bloc
          ..add(const SettingsTransparentChanged(false))
          ..add(const SettingsOpacityChanged(0.75))
          ..add(const SettingsFrostedGlassChanged(false))
          ..add(const SettingsShowCompletedTodosChanged(false))
          ..add(const SettingsShowTimeBadgeChanged(false));
      },
      verify: (bloc) {
        expect(bloc.state.settings, WidgetSettingsEntity.defaults);
        expect(
          bloc.state.draftSettings,
          const WidgetSettingsEntity(
            isTransparentBackground: false,
            backgroundOpacity: 0.75,
            isFrostedGlassEnabled: false,
            showCompletedTodos: false,
            showTimeBadge: false,
          ),
        );
        expect(bloc.state.hasUnsavedChanges, isTrue);
        verifyNever(() => saveSettingsUseCase(any()));
      },
    );

    blocTest<SettingsBloc, SettingsState>(
      'immediately updates themePreference and persists when theme changes',
      build: buildBloc,
      act: (bloc) =>
          bloc.add(const SettingsThemePreferenceChanged(AppThemePreference.dark)),
      expect: () => [
        SettingsState(
          status: SettingsStatus.loaded,
          settings: WidgetSettingsEntity.defaults.copyWith(
            themePreference: AppThemePreference.dark,
          ),
          draftSettings: WidgetSettingsEntity.defaults.copyWith(
            themePreference: AppThemePreference.dark,
          ),
        ),
      ],
      verify: (_) {
        verify(
          () => saveSettingsUseCase(
            WidgetSettingsEntity.defaults.copyWith(
              themePreference: AppThemePreference.dark,
            ),
          ),
        ).called(1);
      },
    );

    blocTest<SettingsBloc, SettingsState>(
      'persists draftSettings when SettingsApplied is dispatched',
      build: buildBloc,
      act: (bloc) {
        bloc
          ..add(const SettingsOpacityChanged(0.80))
          ..add(const SettingsApplied());
      },
      verify: (bloc) {
        final expected =
            WidgetSettingsEntity.defaults.copyWith(backgroundOpacity: 0.80);
        expect(bloc.state.status, SettingsStatus.saved);
        expect(bloc.state.settings, expected);
        expect(bloc.state.draftSettings, expected);
        expect(bloc.state.hasUnsavedChanges, isFalse);
        verify(() => saveSettingsUseCase(expected)).called(1);
      },
    );
  });
}
