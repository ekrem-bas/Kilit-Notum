import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Üçüncü parti asenkron bağımlılıkların DI kaydı.
@module
abstract class RegisterModule {
  @preResolve
  Future<SharedPreferences> get sharedPreferences =>
      SharedPreferences.getInstance();
}
