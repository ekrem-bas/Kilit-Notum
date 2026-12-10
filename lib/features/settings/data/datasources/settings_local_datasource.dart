import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:kilit_notum/core/constants/storage_keys.dart';
import 'package:kilit_notum/features/settings/data/models/widget_settings_model.dart';
import 'package:kilit_notum/features/settings/domain/entities/widget_settings_entity.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Yerel depolama üzerinden widget ve tema ayarlarını okur/yazar.
abstract interface class SettingsLocalDataSource {
  Future<WidgetSettingsModel> getSettings();
  Future<void> saveSettings(WidgetSettingsModel model);
}

@LazySingleton(as: SettingsLocalDataSource)
class SettingsLocalDataSourceImpl implements SettingsLocalDataSource {
  const SettingsLocalDataSourceImpl(this._preferences);

  final SharedPreferences _preferences;

  @override
  Future<WidgetSettingsModel> getSettings() async {
    final raw = _preferences.getString(StorageKeys.widgetSettings);
    if (raw == null || raw.isEmpty) {
      return WidgetSettingsModel.fromEntity(WidgetSettingsEntity.defaults);
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return WidgetSettingsModel.fromJson(decoded);
      }
      if (decoded is Map) {
        return WidgetSettingsModel.fromJson(Map<String, dynamic>.from(decoded));
      }
    } on FormatException {
      return WidgetSettingsModel.fromEntity(WidgetSettingsEntity.defaults);
    } on TypeError {
      return WidgetSettingsModel.fromEntity(WidgetSettingsEntity.defaults);
    }

    return WidgetSettingsModel.fromEntity(WidgetSettingsEntity.defaults);
  }

  @override
  Future<void> saveSettings(WidgetSettingsModel model) async {
    await _preferences.setString(
      StorageKeys.widgetSettings,
      jsonEncode(model.toJson()),
    );
  }
}
