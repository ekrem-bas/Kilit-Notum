import 'package:equatable/equatable.dart';
import 'package:kilit_not/core/constants/editor_constants.dart';
import 'package:kilit_not/features/settings/domain/entities/app_theme_preference.dart';

/// Widget görünüm, şeffaflık, içerik ve tema tercihlerini tutan domain varlığı.
class WidgetSettingsEntity extends Equatable {
  const WidgetSettingsEntity({
    this.isTransparentBackground = true,
    this.backgroundOpacity = EditorConstants.defaultWidgetOpacity,
    this.isFrostedGlassEnabled = true,
    this.showCompletedTodos = true,
    this.showTimeBadge = true,
    this.themePreference = AppThemePreference.system,
  });

  static const WidgetSettingsEntity defaults = WidgetSettingsEntity();

  final bool isTransparentBackground;
  final double backgroundOpacity;
  final bool isFrostedGlassEnabled;
  final bool showCompletedTodos;
  final bool showTimeBadge;
  final AppThemePreference themePreference;

  WidgetSettingsEntity copyWith({
    bool? isTransparentBackground,
    double? backgroundOpacity,
    bool? isFrostedGlassEnabled,
    bool? showCompletedTodos,
    bool? showTimeBadge,
    AppThemePreference? themePreference,
  }) {
    final nextOpacity = (backgroundOpacity ?? this.backgroundOpacity)
        .clamp(EditorConstants.minWidgetOpacity, EditorConstants.maxWidgetOpacity)
        .toDouble();

    return WidgetSettingsEntity(
      isTransparentBackground:
          isTransparentBackground ?? this.isTransparentBackground,
      backgroundOpacity: nextOpacity,
      isFrostedGlassEnabled:
          isFrostedGlassEnabled ?? this.isFrostedGlassEnabled,
      showCompletedTodos: showCompletedTodos ?? this.showCompletedTodos,
      showTimeBadge: showTimeBadge ?? this.showTimeBadge,
      themePreference: themePreference ?? this.themePreference,
    );
  }

  /// Native widget senkronizasyon servisine aktarılacak yalın veri haritası.
  Map<String, dynamic> toSyncPayload() => {
        'isTransparentBackground': isTransparentBackground,
        'backgroundOpacity': backgroundOpacity,
        'isFrostedGlassEnabled': isFrostedGlassEnabled,
        'showCompletedTodos': showCompletedTodos,
        'showTimeBadge': showTimeBadge,
        'themePreference': themePreference.storageKey,
      };

  @override
  List<Object?> get props => [
        isTransparentBackground,
        backgroundOpacity,
        isFrostedGlassEnabled,
        showCompletedTodos,
        showTimeBadge,
        themePreference,
      ];
}
