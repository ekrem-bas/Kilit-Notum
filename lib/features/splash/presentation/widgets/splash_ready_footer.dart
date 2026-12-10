import 'package:kilit_not/core/constants/app_strings.dart';
import 'package:kilit_not/core/theme/app_radii.dart';
import 'package:kilit_not/core/theme/app_spacing.dart';
import 'package:kilit_not/core/theme/app_theme_extension.dart';
import 'package:material_ui/material_ui.dart';

/// Splash ekranının altındaki kilit ekranı widget hazır rozeti.
class SplashReadyFooter extends StatelessWidget {
  const SplashReadyFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterLg,
        vertical: AppSpacing.gutterSm,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: AppRadii.borderFull,
        border: Border.all(
          color: colorScheme.outlineVariant,
          width: AppSpacing.borderWidth,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.lock_outline_rounded,
            size: 16,
            color: colorScheme.primary,
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          Text(
            AppStrings.splashReadyBadge,
            style: context.textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}
