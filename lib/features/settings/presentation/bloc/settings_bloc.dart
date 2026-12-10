import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:kilit_not/features/settings/domain/entities/widget_settings_entity.dart';
import 'package:kilit_not/features/settings/domain/usecases/get_settings_usecase.dart';
import 'package:kilit_not/features/settings/domain/usecases/save_settings_usecase.dart';
import 'package:kilit_not/features/settings/presentation/bloc/settings_event.dart';
import 'package:kilit_not/features/settings/presentation/bloc/settings_state.dart';

@injectable
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc(
    this._getSettingsUseCase,
    this._saveSettingsUseCase,
  ) : super(const SettingsState()) {
    on<SettingsLoaded>(_onLoaded);
    on<SettingsDraftReset>(_onDraftReset);
    on<SettingsTransparentChanged>(_onTransparentChanged);
    on<SettingsOpacityChanged>(_onOpacityChanged);
    on<SettingsFrostedGlassChanged>(_onFrostedGlassChanged);
    on<SettingsShowCompletedTodosChanged>(_onShowCompletedTodosChanged);
    on<SettingsShowTimeBadgeChanged>(_onShowTimeBadgeChanged);
    on<SettingsThemePreferenceChanged>(_onThemePreferenceChanged);
    on<SettingsApplied>(_onApplied);
    on<SettingsTransparencyToggled>(_onTransparencyToggled);
  }

  final GetSettingsUseCase _getSettingsUseCase;
  final SaveSettingsUseCase _saveSettingsUseCase;

  Future<void> _onLoaded(
    SettingsLoaded event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(status: SettingsStatus.loading, clearError: true));
    try {
      final loaded = await _getSettingsUseCase();
      emit(
        state.copyWith(
          status: SettingsStatus.loaded,
          settings: loaded,
          draftSettings: loaded,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: SettingsStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _onDraftReset(
    SettingsDraftReset event,
    Emitter<SettingsState> emit,
  ) {
    emit(
      state.copyWith(
        status: SettingsStatus.loaded,
        draftSettings: state.settings,
        clearError: true,
      ),
    );
  }

  void _onTransparentChanged(
    SettingsTransparentChanged event,
    Emitter<SettingsState> emit,
  ) {
    emit(
      state.copyWith(
        status: SettingsStatus.loaded,
        draftSettings: state.draftSettings.copyWith(
          isTransparentBackground: event.isTransparent,
        ),
      ),
    );
  }

  void _onOpacityChanged(
    SettingsOpacityChanged event,
    Emitter<SettingsState> emit,
  ) {
    emit(
      state.copyWith(
        status: SettingsStatus.loaded,
        draftSettings: state.draftSettings.copyWith(
          backgroundOpacity: event.opacity,
        ),
      ),
    );
  }

  void _onFrostedGlassChanged(
    SettingsFrostedGlassChanged event,
    Emitter<SettingsState> emit,
  ) {
    emit(
      state.copyWith(
        status: SettingsStatus.loaded,
        draftSettings: state.draftSettings.copyWith(
          isFrostedGlassEnabled: event.isEnabled,
        ),
      ),
    );
  }

  void _onShowCompletedTodosChanged(
    SettingsShowCompletedTodosChanged event,
    Emitter<SettingsState> emit,
  ) {
    emit(
      state.copyWith(
        status: SettingsStatus.loaded,
        draftSettings: state.draftSettings.copyWith(
          showCompletedTodos: event.showCompleted,
        ),
      ),
    );
  }

  void _onShowTimeBadgeChanged(
    SettingsShowTimeBadgeChanged event,
    Emitter<SettingsState> emit,
  ) {
    emit(
      state.copyWith(
        status: SettingsStatus.loaded,
        draftSettings: state.draftSettings.copyWith(
          showTimeBadge: event.showTimeBadge,
        ),
      ),
    );
  }

  Future<void> _onThemePreferenceChanged(
    SettingsThemePreferenceChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updatedSettings = state.settings.copyWith(
      themePreference: event.preference,
    );
    final updatedDraft = state.draftSettings.copyWith(
      themePreference: event.preference,
    );

    emit(
      state.copyWith(
        status: SettingsStatus.loaded,
        settings: updatedSettings,
        draftSettings: updatedDraft,
        clearError: true,
      ),
    );

    try {
      await _saveSettingsUseCase(updatedSettings);
    } catch (e) {
      emit(
        state.copyWith(
          status: SettingsStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onApplied(
    SettingsApplied event,
    Emitter<SettingsState> emit,
  ) async {
    await _persistSettings(state.draftSettings, emit);
  }

  Future<void> _onTransparencyToggled(
    SettingsTransparencyToggled event,
    Emitter<SettingsState> emit,
  ) async {
    final nextTransparent = !state.settings.isTransparentBackground;
    final updated = state.settings.copyWith(
      isTransparentBackground: nextTransparent,
    );
    await _persistSettings(updated, emit);
  }

  Future<void> _persistSettings(
    WidgetSettingsEntity nextSettings,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(status: SettingsStatus.saving, clearError: true));
    try {
      await _saveSettingsUseCase(nextSettings);
      emit(
        state.copyWith(
          status: SettingsStatus.saved,
          settings: nextSettings,
          draftSettings: nextSettings,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: SettingsStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
