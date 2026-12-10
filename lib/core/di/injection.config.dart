// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:kilit_notum/core/di/register_module.dart' as _i975;
import 'package:kilit_notum/core/router/app_router.dart' as _i870;
import 'package:kilit_notum/core/services/home_widget_sync_service.dart'
    as _i987;
import 'package:kilit_notum/core/services/lock_widget_sync_service.dart'
    as _i759;
import 'package:kilit_notum/features/note/data/datasources/note_local_datasource.dart'
    as _i342;
import 'package:kilit_notum/features/note/data/repositories/note_repository_impl.dart'
    as _i695;
import 'package:kilit_notum/features/note/domain/repositories/note_repository.dart'
    as _i228;
import 'package:kilit_notum/features/note/domain/usecases/clear_note_usecase.dart'
    as _i766;
import 'package:kilit_notum/features/note/domain/usecases/get_note_usecase.dart'
    as _i182;
import 'package:kilit_notum/features/note/domain/usecases/save_note_usecase.dart'
    as _i473;
import 'package:kilit_notum/features/note/presentation/bloc/note_bloc.dart'
    as _i578;
import 'package:kilit_notum/features/settings/data/datasources/settings_local_datasource.dart'
    as _i224;
import 'package:kilit_notum/features/settings/data/repositories/settings_repository_impl.dart'
    as _i714;
import 'package:kilit_notum/features/settings/domain/repositories/settings_repository.dart'
    as _i697;
import 'package:kilit_notum/features/settings/domain/usecases/get_settings_usecase.dart'
    as _i348;
import 'package:kilit_notum/features/settings/domain/usecases/save_settings_usecase.dart'
    as _i51;
import 'package:kilit_notum/features/settings/presentation/bloc/settings_bloc.dart'
    as _i723;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    await gh.factoryAsync<_i460.SharedPreferences>(
      () => registerModule.sharedPreferences,
      preResolve: true,
    );
    gh.lazySingleton<_i870.AppRouter>(() => _i870.AppRouter());
    gh.lazySingleton<_i224.SettingsLocalDataSource>(
      () => _i224.SettingsLocalDataSourceImpl(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i342.NoteLocalDataSource>(
      () => _i342.NoteLocalDataSourceImpl(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i228.NoteRepository>(
      () => _i695.NoteRepositoryImpl(gh<_i342.NoteLocalDataSource>()),
    );
    gh.lazySingleton<_i987.HomeWidgetClient>(
      () => _i987.FlutterHomeWidgetClient(),
    );
    gh.lazySingleton<_i697.SettingsRepository>(
      () => _i714.SettingsRepositoryImpl(gh<_i224.SettingsLocalDataSource>()),
    );
    gh.lazySingleton<_i759.LockWidgetSyncService>(
      () => _i987.HomeWidgetSyncService(gh<_i987.HomeWidgetClient>()),
    );
    gh.lazySingleton<_i348.GetSettingsUseCase>(
      () => _i348.GetSettingsUseCase(gh<_i697.SettingsRepository>()),
    );
    gh.lazySingleton<_i51.SaveSettingsUseCase>(
      () => _i51.SaveSettingsUseCase(
        gh<_i697.SettingsRepository>(),
        gh<_i759.LockWidgetSyncService>(),
      ),
    );
    gh.lazySingleton<_i766.ClearNoteUseCase>(
      () => _i766.ClearNoteUseCase(
        gh<_i228.NoteRepository>(),
        gh<_i759.LockWidgetSyncService>(),
      ),
    );
    gh.lazySingleton<_i182.GetNoteUseCase>(
      () => _i182.GetNoteUseCase(
        gh<_i228.NoteRepository>(),
        gh<_i759.LockWidgetSyncService>(),
      ),
    );
    gh.lazySingleton<_i473.SaveNoteUseCase>(
      () => _i473.SaveNoteUseCase(
        gh<_i228.NoteRepository>(),
        gh<_i759.LockWidgetSyncService>(),
      ),
    );
    gh.factory<_i723.SettingsBloc>(
      () => _i723.SettingsBloc(
        gh<_i348.GetSettingsUseCase>(),
        gh<_i51.SaveSettingsUseCase>(),
      ),
    );
    gh.factory<_i578.NoteBloc>(
      () => _i578.NoteBloc(
        gh<_i182.GetNoteUseCase>(),
        gh<_i473.SaveNoteUseCase>(),
        gh<_i766.ClearNoteUseCase>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i975.RegisterModule {}
