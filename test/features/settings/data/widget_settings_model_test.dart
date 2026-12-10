import 'package:flutter_test/flutter_test.dart';
import 'package:kilit_notum/core/constants/editor_constants.dart';
import 'package:kilit_notum/features/settings/data/models/widget_settings_model.dart';
import 'package:kilit_notum/features/settings/domain/entities/app_theme_preference.dart';
import 'package:kilit_notum/features/settings/domain/entities/widget_settings_entity.dart';

void main() {
  group('WidgetSettingsModel', () {
    test('serializes and deserializes all fields accurately', () {
      const model = WidgetSettingsModel(
        isTransparentBackground: false,
        backgroundOpacity: 0.75,
        showCompletedTodos: false,
        showTimeBadge: false,
        themePreference: AppThemePreference.dark,
      );

      final decoded = WidgetSettingsModel.fromJson(model.toJson());
      expect(decoded, model);
    });

    test('falls back to defaults for missing or invalid fields', () {
      final decoded = WidgetSettingsModel.fromJson(const {});
      expect(
        decoded,
        WidgetSettingsModel.fromEntity(WidgetSettingsEntity.defaults),
      );
    });

    test('clamps backgroundOpacity within allowed editor bounds', () {
      final tooLow = WidgetSettingsModel.fromJson(const {
        'backgroundOpacity': 0.0,
      });
      final tooHigh = WidgetSettingsModel.fromJson(const {
        'backgroundOpacity': 1.5,
      });

      expect(tooLow.backgroundOpacity, EditorConstants.minWidgetOpacity);
      expect(tooHigh.backgroundOpacity, EditorConstants.maxWidgetOpacity);
    });
  });
}
