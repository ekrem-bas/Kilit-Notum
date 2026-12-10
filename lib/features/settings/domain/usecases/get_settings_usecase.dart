import 'package:injectable/injectable.dart';
import 'package:kilit_notum/features/settings/domain/entities/widget_settings_entity.dart';
import 'package:kilit_notum/features/settings/domain/repositories/settings_repository.dart';

/// Kayıtlı widget ve tema ayarlarını getirir.
@lazySingleton
class GetSettingsUseCase {
  const GetSettingsUseCase(this._repository);

  final SettingsRepository _repository;

  Future<WidgetSettingsEntity> call() => _repository.getSettings();
}
