import 'package:kilit_notum/core/constants/app_strings.dart';
import 'package:kilit_notum/core/theme/app_radii.dart';
import 'package:kilit_notum/core/theme/app_spacing.dart';
import 'package:kilit_notum/core/theme/app_theme_extension.dart';
import 'package:kilit_notum/core/widgets/app_logo_badge.dart';
import 'package:material_ui/material_ui.dart';

/// Splash ekranının orta bölümündeki uygulama ikonu, başlık ve slogan alanı.
class SplashBrandSection extends StatelessWidget {
  const SplashBrandSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppLogoBadge(
            size: 112,
            borderRadius: AppRadii.borderXl,
          ),
          const SizedBox(height: AppSpacing.gutterLg),
          Text(
            AppStrings.appName,
            style: context.kilitTheme.displayMobile,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          Text(
            AppStrings.splashTagline,
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
