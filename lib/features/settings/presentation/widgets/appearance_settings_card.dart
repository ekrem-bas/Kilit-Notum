import 'package:kilit_notum/core/constants/app_strings.dart';
import 'package:kilit_notum/core/constants/editor_constants.dart';
import 'package:kilit_notum/core/theme/app_motion.dart';
import 'package:kilit_notum/core/theme/app_spacing.dart';
import 'package:kilit_notum/core/theme/app_theme_extension.dart';
import 'package:kilit_notum/core/widgets/app_checkbox_tile.dart';
import 'package:kilit_notum/core/widgets/app_surface_card.dart';
import 'package:kilit_notum/features/settings/domain/entities/widget_settings_entity.dart';
import 'package:material_ui/material_ui.dart';

/// Görünüm ve Şeffaflık ayarları kartı: şeffaf arka plan ve opaklık kaydırıcısı.
class AppearanceSettingsCard extends StatelessWidget {
  const AppearanceSettingsCard({
    super.key,
    required this.settings,
    required this.onTransparentChanged,
    required this.onOpacityChanged,
  });

  final WidgetSettingsEntity settings;
  final ValueChanged<bool> onTransparentChanged;
  final ValueChanged<double> onOpacityChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final opacityPercent = (settings.backgroundOpacity * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppStrings.appearanceSectionTitle,
          style: context.textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.gutterMd),
        AppSurfaceCard(
          child: Column(
            children: [
              AppCheckboxTile(
                title: AppStrings.transparentBackgroundTitle,
                subtitle: AppStrings.transparentBackgroundSubtitle,
                value: settings.isTransparentBackground,
                onChanged: onTransparentChanged,
              ),
              const Divider(),
              IgnorePointer(
                ignoring: !settings.isTransparentBackground,
                child: AnimatedOpacity(
                  opacity: settings.isTransparentBackground ? 1.0 : 0.42,
                  duration: AppMotion.stateChange,
                  curve: AppMotion.stateChangeCurve,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.gutterLg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              AppStrings.backgroundOpacityLabel,
                              style: context.textTheme.bodyMedium,
                            ),
                            Text(
                              '%$opacityPercent',
                              style: context.kilitTheme.monoSmall.copyWith(
                                color: colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.gutterXs),
                        Slider(
                          min: EditorConstants.minWidgetOpacity,
                          max: EditorConstants.maxWidgetOpacity,
                          value: settings.backgroundOpacity,
                          onChanged: onOpacityChanged,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
