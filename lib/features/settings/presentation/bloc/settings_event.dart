import 'package:equatable/equatable.dart';
import 'package:kilit_not/features/settings/domain/entities/app_theme_preference.dart';

sealed class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

final class SettingsLoaded extends SettingsEvent {
  const SettingsLoaded();
}

final class SettingsDraftReset extends SettingsEvent {
  const SettingsDraftReset();
}

final class SettingsTransparentChanged extends SettingsEvent {
  const SettingsTransparentChanged(this.isTransparent);

  final bool isTransparent;

  @override
  List<Object?> get props => [isTransparent];
}

final class SettingsOpacityChanged extends SettingsEvent {
  const SettingsOpacityChanged(this.opacity);

  final double opacity;

  @override
  List<Object?> get props => [opacity];
}

final class SettingsFrostedGlassChanged extends SettingsEvent {
  const SettingsFrostedGlassChanged(this.isEnabled);

  final bool isEnabled;

  @override
  List<Object?> get props => [isEnabled];
}

final class SettingsShowCompletedTodosChanged extends SettingsEvent {
  const SettingsShowCompletedTodosChanged(this.showCompleted);

  final bool showCompleted;

  @override
  List<Object?> get props => [showCompleted];
}

final class SettingsShowTimeBadgeChanged extends SettingsEvent {
  const SettingsShowTimeBadgeChanged(this.showTimeBadge);

  final bool showTimeBadge;

  @override
  List<Object?> get props => [showTimeBadge];
}

final class SettingsThemePreferenceChanged extends SettingsEvent {
  const SettingsThemePreferenceChanged(this.preference);

  final AppThemePreference preference;

  @override
  List<Object?> get props => [preference];
}

final class SettingsApplied extends SettingsEvent {
  const SettingsApplied();
}

final class SettingsTransparencyToggled extends SettingsEvent {
  const SettingsTransparencyToggled();
}
