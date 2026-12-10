import 'package:injectable/injectable.dart';
import 'package:kilit_notum/core/services/lock_widget_sync_service.dart';
import 'package:kilit_notum/features/settings/domain/entities/widget_settings_entity.dart';
import 'package:kilit_notum/features/settings/domain/repositories/settings_repository.dart';

/// Ayarları kalıcı depoya kaydeder ve kilit ekranı widget'ını günceller.
@lazySingleton
class SaveSettingsUseCase {
  const SaveSettingsUseCase(
    this._repository,
    this._lockWidgetSyncService,
  );

  final SettingsRepository _repository;
  final LockWidgetSyncService _lockWidgetSyncService;

  Future<void> call(WidgetSettingsEntity settings) async {
    await _repository.saveSettings(settings);
    await _lockWidgetSyncService.syncSettingsPayload(settings.toSyncPayload());
  }
}
