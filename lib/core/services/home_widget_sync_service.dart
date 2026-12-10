import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';
import 'package:injectable/injectable.dart';
import 'package:kilit_not/core/services/lock_widget_sync_service.dart';

/// Native widget paylaşımlı depolama ve sağlayıcı sabitleri.
abstract final class HomeWidgetConfig {
  static const String appGroupId = 'group.com.ekrembas.KilitNotum';
  static const String androidProviderName = 'KilitNotWidgetProvider';
  static const String androidLockProviderName = 'KilitNotLockWidgetProvider';
  static const String iOSWidgetName = 'KilitNotWidget';

  static const String notePayloadKey = 'kilit_not_note_json';
  static const String settingsPayloadKey = 'kilit_not_settings_json';
  static const String noteTitleKey = 'kilit_not_title';
  static const String noteBodyKey = 'kilit_not_plain_body';
  static const String noteTimeKey = 'kilit_not_time_badge';
  static const String widgetDirtyKey = 'kilit_not_widget_dirty';
}

/// Test edilebilirlik için `HomeWidget` eklentisi sarmalayıcısı.
abstract interface class HomeWidgetClient {
  Future<void> setAppGroupId(String groupId);
  Future<void> saveWidgetData<T>(String id, T? data);
  Future<T?> getWidgetData<T>(String id, {T? defaultValue});
  Future<void> updateWidget({
    required String androidName,
    String? iOSName,
  });
}

@LazySingleton(as: HomeWidgetClient)
class FlutterHomeWidgetClient implements HomeWidgetClient {
  @override
  Future<void> setAppGroupId(String groupId) =>
      HomeWidget.setAppGroupId(groupId);

  @override
  Future<void> saveWidgetData<T>(String id, T? data) =>
      HomeWidget.saveWidgetData<T>(id, data);

  @override
  Future<T?> getWidgetData<T>(String id, {T? defaultValue}) =>
      HomeWidget.getWidgetData<T>(id, defaultValue: defaultValue);

  @override
  Future<void> updateWidget({
    required String androidName,
    String? iOSName,
  }) =>
      HomeWidget.updateWidget(
        androidName: androidName,
        iOSName: iOSName,
      );
}

/// Not ve ayar verilerini `home_widget` üzerinden Android/iOS native widget'larına aktarır.
@LazySingleton(as: LockWidgetSyncService)
class HomeWidgetSyncService implements LockWidgetSyncService {
  HomeWidgetSyncService(this._client);

  final HomeWidgetClient _client;
  bool _appGroupInitialized = false;

  Future<void> _ensureAppGroup() async {
    if (_appGroupInitialized) return;
    await _client.setAppGroupId(HomeWidgetConfig.appGroupId);
    _appGroupInitialized = true;
  }

  Future<void> _updateAllWidgets() async {
    await _client.updateWidget(
      androidName: HomeWidgetConfig.androidProviderName,
      iOSName: HomeWidgetConfig.iOSWidgetName,
    );
    await _client.updateWidget(
      androidName: HomeWidgetConfig.androidLockProviderName,
    );
  }

  @override
  Future<void> syncNotePayload(Map<String, dynamic> payload) async {
    if (kIsWeb) return;
    try {
      await _ensureAppGroup();
      await _client.saveWidgetData<String>(
        HomeWidgetConfig.notePayloadKey,
        jsonEncode(payload),
      );
      await _client.saveWidgetData<String>(
        HomeWidgetConfig.noteTitleKey,
        payload['title'] as String? ?? '',
      );
      await _client.saveWidgetData<String>(
        HomeWidgetConfig.noteBodyKey,
        payload['plainBody'] as String? ?? '',
      );
      await _client.saveWidgetData<String?>(
        HomeWidgetConfig.noteTimeKey,
        payload['displayTimeBadge'] as String?,
      );
      await _client.saveWidgetData<bool>(
        HomeWidgetConfig.widgetDirtyKey,
        false,
      );
      await _updateAllWidgets();
    } on MissingPluginException {
      // Test veya desteklenmeyen platformlarda sessizce yoksay.
    } on PlatformException {
      // Native widget henüz eklenmediyse ana uygulama akışını kesme.
    }
  }

  @override
  Future<void> syncSettingsPayload(Map<String, dynamic> payload) async {
    if (kIsWeb) return;
    try {
      await _ensureAppGroup();
      await _client.saveWidgetData<String>(
        HomeWidgetConfig.settingsPayloadKey,
        jsonEncode(payload),
      );
      await _updateAllWidgets();
    } on MissingPluginException {
      // Test veya desteklenmeyen platformlarda sessizce yoksay.
    } on PlatformException {
      // Native widget henüz eklenmediyse ana uygulama akışını kesme.
    }
  }

  @override
  Future<Map<String, dynamic>?> consumePendingWidgetNoteUpdate() async {
    if (kIsWeb) return null;
    try {
      await _ensureAppGroup();
      final isDirty = await _client.getWidgetData<bool>(
        HomeWidgetConfig.widgetDirtyKey,
        defaultValue: false,
      );
      if (isDirty != true) return null;

      final raw = await _client.getWidgetData<String>(
        HomeWidgetConfig.notePayloadKey,
      );
      await _client.saveWidgetData<bool>(
        HomeWidgetConfig.widgetDirtyKey,
        false,
      );
      if (raw == null || raw.isEmpty) return null;

      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
      return null;
    } on FormatException {
      return null;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}
