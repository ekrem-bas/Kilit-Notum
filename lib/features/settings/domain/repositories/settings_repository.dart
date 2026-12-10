import 'package:kilit_notum/features/settings/domain/entities/widget_settings_entity.dart';

/// Widget ve tema ayarları için repository sözleşmesi.
abstract interface class SettingsRepository {
  Future<WidgetSettingsEntity> getSettings();
  Future<void> saveSettings(WidgetSettingsEntity settings);
}
