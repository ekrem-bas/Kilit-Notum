import 'package:flutter_test/flutter_test.dart';
import 'package:kilit_notum/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:kilit_notum/features/settings/data/models/widget_settings_model.dart';
import 'package:kilit_notum/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:kilit_notum/features/settings/domain/entities/app_theme_preference.dart';
import 'package:kilit_notum/features/settings/domain/entities/widget_settings_entity.dart';
import 'package:mocktail/mocktail.dart';

class _MockSettingsLocalDataSource extends Mock
    implements SettingsLocalDataSource {}

void main() {
  late _MockSettingsLocalDataSource dataSource;
  late SettingsRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(
      WidgetSettingsModel.fromEntity(WidgetSettingsEntity.defaults),
    );
  });

  setUp(() {
    dataSource = _MockSettingsLocalDataSource();
    repository = SettingsRepositoryImpl(dataSource);
  });

  test('getSettings delegates to local data source', () async {
    const expected = WidgetSettingsModel(
      themePreference: AppThemePreference.dark,
    );
    when(() => dataSource.getSettings()).thenAnswer((_) async => expected);

    final result = await repository.getSettings();

    expect(result, expected);
    verify(() => dataSource.getSettings()).called(1);
  });

  test('saveSettings converts entity to model and persists it', () async {
    const entity = WidgetSettingsEntity(
      isTransparentBackground: false,
      backgroundOpacity: 0.65,
      themePreference: AppThemePreference.light,
    );
    when(() => dataSource.saveSettings(any())).thenAnswer((_) async {});

    await repository.saveSettings(entity);

    verify(
      () => dataSource.saveSettings(WidgetSettingsModel.fromEntity(entity)),
    ).called(1);
  });
}
