import 'package:kilit_not/core/constants/app_strings.dart';
import 'package:kilit_not/core/di/injection.dart';
import 'package:kilit_not/core/router/app_router.dart';
import 'package:kilit_not/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const KilitNotApp());
}

class KilitNotApp extends StatelessWidget {
  const KilitNotApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appRouter = getIt<AppRouter>();

    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: appRouter.router,
    );
  }
}
