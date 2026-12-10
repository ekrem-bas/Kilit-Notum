import 'package:go_router/go_router.dart';
import 'package:injectable/injectable.dart';
import 'package:kilit_notum/core/router/app_routes.dart';
import 'package:kilit_notum/features/lock_preview/presentation/pages/lock_screen_preview_page.dart';
import 'package:kilit_notum/features/note/presentation/pages/note_editor_page.dart';
import 'package:kilit_notum/features/settings/presentation/pages/widget_settings_page.dart';
import 'package:kilit_notum/features/splash/presentation/pages/splash_page.dart';

/// Uygulamanın merkezi GoRouter yapılandırması.
@lazySingleton
class AppRouter {
  late final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: AppRoutes.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.home,
        name: AppRoutes.home,
        builder: (context, state) => const NoteEditorPage(),
      ),
      GoRoute(
        path: AppRoutes.widgetSettings,
        name: AppRoutes.widgetSettings,
        builder: (context, state) => const WidgetSettingsPage(),
      ),
      GoRoute(
        path: AppRoutes.lockPreview,
        name: AppRoutes.lockPreview,
        builder: (context, state) => const LockScreenPreviewPage(),
      ),
    ],
  );
}
