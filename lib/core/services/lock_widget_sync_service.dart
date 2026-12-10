import 'package:injectable/injectable.dart';

/// Native kilit/ana ekran widget'ına veri aktarım sözleşmesi.
/// Faz 6'da `home_widget` implementasyonu ile değiştirilecektir.
abstract interface class LockWidgetSyncService {
  Future<void> syncNotePayload(Map<String, dynamic> payload);
  Future<void> syncSettingsPayload(Map<String, dynamic> payload);
}

/// Faz 1-5 süresince kullanılan no-op senkronizasyon servisi.
@LazySingleton(as: LockWidgetSyncService)
class NoOpLockWidgetSyncService implements LockWidgetSyncService {
  @override
  Future<void> syncNotePayload(Map<String, dynamic> payload) async {}

  @override
  Future<void> syncSettingsPayload(Map<String, dynamic> payload) async {}
}
