import 'package:kilit_not/core/constants/editor_constants.dart';
import 'package:kilit_not/features/settings/domain/entities/app_theme_preference.dart';
import 'package:kilit_not/features/settings/domain/entities/widget_settings_entity.dart';

/// `WidgetSettingsEntity` için JSON serileştirme modeli.
class WidgetSettingsModel extends WidgetSettingsEntity {
  const WidgetSettingsModel({
    super.isTransparentBackground,
    super.backgroundOpacity,
    super.isFrostedGlassEnabled,
    super.showCompletedTodos,
    super.showTimeBadge,
    super.themePreference,
  });

  factory WidgetSettingsModel.fromEntity(WidgetSettingsEntity entity) {
    return WidgetSettingsModel(
      isTransparentBackground: entity.isTransparentBackground,
      backgroundOpacity: entity.backgroundOpacity,
      isFrostedGlassEnabled: entity.isFrostedGlassEnabled,
      showCompletedTodos: entity.showCompletedTodos,
      showTimeBadge: entity.showTimeBadge,
      themePreference: entity.themePreference,
    );
  }

  factory WidgetSettingsModel.fromJson(Map<String, dynamic> json) {
    const defaults = WidgetSettingsEntity.defaults;
    final rawOpacity = json['backgroundOpacity'];
    final parsedOpacity = rawOpacity is num
        ? rawOpacity
            .toDouble()
            .clamp(
              EditorConstants.minWidgetOpacity,
              EditorConstants.maxWidgetOpacity,
            )
            .toDouble()
        : defaults.backgroundOpacity;

    return WidgetSettingsModel(
      isTransparentBackground: json['isTransparentBackground'] is bool
          ? json['isTransparentBackground'] as bool
          : defaults.isTransparentBackground,
      backgroundOpacity: parsedOpacity,
      isFrostedGlassEnabled: json['isFrostedGlassEnabled'] is bool
          ? json['isFrostedGlassEnabled'] as bool
          : defaults.isFrostedGlassEnabled,
      showCompletedTodos: json['showCompletedTodos'] is bool
          ? json['showCompletedTodos'] as bool
          : defaults.showCompletedTodos,
      showTimeBadge: json['showTimeBadge'] is bool
          ? json['showTimeBadge'] as bool
          : defaults.showTimeBadge,
      themePreference: AppThemePreference.fromStorageKey(
        json['themePreference'] as String?,
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        'isTransparentBackground': isTransparentBackground,
        'backgroundOpacity': backgroundOpacity,
        'isFrostedGlassEnabled': isFrostedGlassEnabled,
        'showCompletedTodos': showCompletedTodos,
        'showTimeBadge': showTimeBadge,
        'themePreference': themePreference.storageKey,
      };
}
