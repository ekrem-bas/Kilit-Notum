import 'package:kilit_notum/core/constants/app_strings.dart';
import 'package:kilit_notum/core/theme/app_motion.dart';
import 'package:kilit_notum/core/theme/app_radii.dart';
import 'package:kilit_notum/core/theme/app_spacing.dart';
import 'package:kilit_notum/core/theme/app_theme_extension.dart';
import 'package:kilit_notum/core/widgets/app_surface_card.dart';
import 'package:kilit_notum/features/settings/domain/entities/app_theme_preference.dart';
import 'package:material_ui/material_ui.dart';

/// Uygulama teması seçicisi (Sistem / Açık / Koyu).
class ThemeModeCard extends StatelessWidget {
  const ThemeModeCard({
    super.key,
    required this.selectedTheme,
    required this.onThemeChanged,
  });

  final AppThemePreference selectedTheme;
  final ValueChanged<AppThemePreference> onThemeChanged;

  @override
  Widget build(BuildContext context) {
    const options = [
      (
        AppThemePreference.system,
        AppStrings.themeSystem,
        Icons.brightness_auto_rounded,
      ),
      (
        AppThemePreference.light,
        AppStrings.themeLight,
        Icons.light_mode_rounded,
      ),
      (
        AppThemePreference.dark,
        AppStrings.themeDark,
        Icons.dark_mode_rounded,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppStrings.themeSectionTitle,
          style: context.textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.gutterMd),
        AppSurfaceCard(
          padding: const EdgeInsets.all(AppSpacing.gutterSm),
          child: Row(
            children: [
              for (var i = 0; i < options.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.gutterSm),
                Expanded(
                  child: _ThemeOptionButton(
                    label: options[i].$2,
                    icon: options[i].$3,
                    isSelected: selectedTheme == options[i].$1,
                    onTap: () => onThemeChanged(options[i].$1),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ThemeOptionButton extends StatelessWidget {
  const _ThemeOptionButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final foreground = isSelected
        ? colorScheme.onPrimary
        : colorScheme.onSurfaceVariant;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.borderMd,
        child: AnimatedContainer(
          duration: AppMotion.stateChange,
          curve: AppMotion.stateChangeCurve,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutterSm,
            vertical: AppSpacing.gutterMd,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? colorScheme.primary
                : colorScheme.surfaceContainer,
            borderRadius: AppRadii.borderMd,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: foreground),
              const SizedBox(width: AppSpacing.gutterXs),
              Flexible(
                child: Text(
                  label,
                  style: context.textTheme.labelLarge?.copyWith(
                    color: foreground,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
