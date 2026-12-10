import 'package:equatable/equatable.dart';
import 'package:kilit_not/features/settings/domain/entities/app_theme_preference.dart';
import 'package:kilit_not/features/settings/domain/entities/widget_settings_entity.dart';
import 'package:material_ui/material_ui.dart';

enum SettingsStatus { initial, loading, loaded, saving, saved, failure }

class SettingsState extends Equatable {
  const SettingsState({
    this.status = SettingsStatus.initial,
    this.settings = WidgetSettingsEntity.defaults,
    this.draftSettings = WidgetSettingsEntity.defaults,
    this.errorMessage,
  });

  final SettingsStatus status;
  final WidgetSettingsEntity settings;
  final WidgetSettingsEntity draftSettings;
  final String? errorMessage;

  ThemeMode get themeMode => switch (settings.themePreference) {
        AppThemePreference.system => ThemeMode.system,
        AppThemePreference.light => ThemeMode.light,
        AppThemePreference.dark => ThemeMode.dark,
      };

  bool get hasUnsavedChanges => settings != draftSettings;

  SettingsState copyWith({
    SettingsStatus? status,
    WidgetSettingsEntity? settings,
    WidgetSettingsEntity? draftSettings,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SettingsState(
      status: status ?? this.status,
      settings: settings ?? this.settings,
      draftSettings: draftSettings ?? this.draftSettings,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, settings, draftSettings, errorMessage];
}
