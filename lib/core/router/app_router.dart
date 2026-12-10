import 'package:go_router/go_router.dart';
import 'package:injectable/injectable.dart';
import 'package:kilit_not/core/constants/app_strings.dart';
import 'package:kilit_not/core/router/app_routes.dart';
import 'package:kilit_not/core/theme/app_spacing.dart';
import 'package:kilit_not/core/theme/app_theme_extension.dart';
import 'package:material_ui/material_ui.dart';

/// Uygulamanın merkezi GoRouter yapılandırması.
@lazySingleton
class AppRouter {
  late final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: AppRoutes.splash,
        builder: (context, state) => const _PhasePlaceholderPage(
          title: AppStrings.appName,
          subtitle: AppStrings.splashTagline,
        ),
      ),
      GoRoute(
        path: AppRoutes.home,
        name: AppRoutes.home,
        builder: (context, state) => const _PhasePlaceholderPage(
          title: AppStrings.appName,
          subtitle: AppStrings.statusEmpty,
        ),
      ),
      GoRoute(
        path: AppRoutes.widgetSettings,
        name: AppRoutes.widgetSettings,
        builder: (context, state) => const _PhasePlaceholderPage(
          title: AppStrings.widgetSettingsTitle,
          subtitle: AppStrings.appearanceSectionTitle,
        ),
      ),
      GoRoute(
        path: AppRoutes.lockPreview,
        name: AppRoutes.lockPreview,
        builder: (context, state) => const _PhasePlaceholderPage(
          title: AppStrings.lockPreviewTitle,
          subtitle: AppStrings.transparentOn,
        ),
      ),
    ],
  );
}

class _PhasePlaceholderPage extends StatelessWidget {
  const _PhasePlaceholderPage({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.pageMargin),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: context.textTheme.headlineMedium),
                const SizedBox(height: AppSpacing.gutterSm),
                Text(
                  subtitle,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
