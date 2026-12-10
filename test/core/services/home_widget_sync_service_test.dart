import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kilit_notum/core/services/home_widget_sync_service.dart';
import 'package:mocktail/mocktail.dart';

class _MockHomeWidgetClient extends Mock implements HomeWidgetClient {}

void main() {
  late _MockHomeWidgetClient client;
  late HomeWidgetSyncService service;

  setUp(() {
    client = _MockHomeWidgetClient();
    service = HomeWidgetSyncService(client);

    when(() => client.setAppGroupId(any())).thenAnswer((_) async {});
    when(() => client.saveWidgetData<String>(any(), any()))
        .thenAnswer((_) async {});
    when(() => client.saveWidgetData<String?>(any(), any()))
        .thenAnswer((_) async {});
    when(() => client.saveWidgetData<bool>(any(), any()))
        .thenAnswer((_) async {});
    when(
      () => client.getWidgetData<bool>(
        any(),
        defaultValue: any(named: 'defaultValue'),
      ),
    ).thenAnswer((_) async => false);
    when(() => client.getWidgetData<String>(any()))
        .thenAnswer((_) async => null);
    when(
      () => client.updateWidget(
        androidName: any(named: 'androidName'),
        iOSName: any(named: 'iOSName'),
      ),
    ).thenAnswer((_) async {});
  });

  test(
    'syncNotePayload initializes AppGroup once, saves keys, and updates widget',
    () async {
      final payload = {
        'title': 'Akşam Planı',
        'plainBody': '☐ Ekmek al',
        'displayTimeBadge': '19:30',
      };

      await service.syncNotePayload(payload);
      await service.syncNotePayload(payload);

      verify(() => client.setAppGroupId(HomeWidgetConfig.appGroupId)).called(1);
      verify(
        () => client.saveWidgetData<String>(
          HomeWidgetConfig.notePayloadKey,
          jsonEncode(payload),
        ),
      ).called(2);
      verify(
        () => client.saveWidgetData<String>(
          HomeWidgetConfig.noteTitleKey,
          'Akşam Planı',
        ),
      ).called(2);
      verify(
        () => client.saveWidgetData<String>(
          HomeWidgetConfig.noteBodyKey,
          '☐ Ekmek al',
        ),
      ).called(2);
      verify(
        () => client.saveWidgetData<String?>(
          HomeWidgetConfig.noteTimeKey,
          '19:30',
        ),
      ).called(2);
      verify(
        () => client.updateWidget(
          androidName: HomeWidgetConfig.androidProviderName,
          iOSName: HomeWidgetConfig.iOSWidgetName,
        ),
      ).called(2);
      verify(
        () => client.updateWidget(
          androidName: HomeWidgetConfig.androidLockProviderName,
        ),
      ).called(2);
    },
  );

  test('syncSettingsPayload saves settings json and updates widget', () async {
    final payload = {
      'isTransparentBackground': true,
      'backgroundOpacity': 0.4,
    };

    await service.syncSettingsPayload(payload);

    verify(
      () => client.saveWidgetData<String>(
        HomeWidgetConfig.settingsPayloadKey,
        jsonEncode(payload),
      ),
    ).called(1);
    verify(
      () => client.updateWidget(
        androidName: HomeWidgetConfig.androidProviderName,
        iOSName: HomeWidgetConfig.iOSWidgetName,
      ),
    ).called(1);
    verify(
      () => client.updateWidget(
        androidName: HomeWidgetConfig.androidLockProviderName,
      ),
    ).called(1);
  });

  test('catches MissingPluginException gracefully without throwing', () async {
    when(() => client.setAppGroupId(any()))
        .thenThrow(MissingPluginException('not registered'));

    await expectLater(
      service.syncNotePayload({'title': 'Test'}),
      completes,
    );
    await expectLater(
      service.syncSettingsPayload({'isTransparentBackground': true}),
      completes,
    );
  });

  test('consumePendingWidgetNoteUpdate returns decoded payload and resets dirty flag', () async {
    final payload = {
      'title': 'Akşam Planı',
      'segments': [
        {'text': '☑ Ekmek al'},
      ],
      'todos': <Map<String, dynamic>>[],
    };
    when(
      () => client.getWidgetData<bool>(
        HomeWidgetConfig.widgetDirtyKey,
        defaultValue: false,
      ),
    ).thenAnswer((_) async => true);
    when(() => client.getWidgetData<String>(HomeWidgetConfig.notePayloadKey))
        .thenAnswer((_) async => jsonEncode(payload));

    final result = await service.consumePendingWidgetNoteUpdate();

    expect(result, isNotNull);
    expect(result!['title'], 'Akşam Planı');
    verify(
      () => client.saveWidgetData<bool>(HomeWidgetConfig.widgetDirtyKey, false),
    ).called(1);
  });
}
