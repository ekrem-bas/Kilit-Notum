/// Native kilit/ana ekran widget'ına veri aktarım sözleşmesi.
abstract interface class LockWidgetSyncService {
  Future<void> syncNotePayload(Map<String, dynamic> payload);
  Future<void> syncSettingsPayload(Map<String, dynamic> payload);
  Future<Map<String, dynamic>?> consumePendingWidgetNoteUpdate();
}

/// Testlerde veya platform eklentisi yokken kullanılabilen boş senkronizasyon servisi.
class NoOpLockWidgetSyncService implements LockWidgetSyncService {
  @override
  Future<void> syncNotePayload(Map<String, dynamic> payload) async {}

  @override
  Future<void> syncSettingsPayload(Map<String, dynamic> payload) async {}

  @override
  Future<Map<String, dynamic>?> consumePendingWidgetNoteUpdate() async => null;
}
