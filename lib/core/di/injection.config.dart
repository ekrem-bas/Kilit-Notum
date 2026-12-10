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
import 'package:kilit_not/core/di/register_module.dart' as _i975;
import 'package:kilit_not/core/router/app_router.dart' as _i870;
import 'package:kilit_not/core/services/lock_widget_sync_service.dart' as _i759;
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
    gh.lazySingleton<_i759.LockWidgetSyncService>(
      () => _i759.NoOpLockWidgetSyncService(),
    );
    return this;
  }
}

class _$RegisterModule extends _i975.RegisterModule {}
