import 'package:injectable/injectable.dart';
import 'package:kilit_notum/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:kilit_notum/features/settings/data/models/widget_settings_model.dart';
import 'package:kilit_notum/features/settings/domain/entities/widget_settings_entity.dart';
import 'package:kilit_notum/features/settings/domain/repositories/settings_repository.dart';

@LazySingleton(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._localDataSource);

  final SettingsLocalDataSource _localDataSource;

  @override
  Future<WidgetSettingsEntity> getSettings() => _localDataSource.getSettings();

  @override
  Future<void> saveSettings(WidgetSettingsEntity settings) {
    return _localDataSource.saveSettings(
      WidgetSettingsModel.fromEntity(settings),
    );
  }
}
