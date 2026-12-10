import 'package:kilit_notum/core/constants/app_strings.dart';
import 'package:kilit_notum/core/theme/app_spacing.dart';
import 'package:kilit_notum/core/theme/app_theme_extension.dart';
import 'package:kilit_notum/core/widgets/app_checkbox_tile.dart';
import 'package:kilit_notum/core/widgets/app_surface_card.dart';
import 'package:kilit_notum/features/settings/domain/entities/widget_settings_entity.dart';
import 'package:material_ui/material_ui.dart';

/// İçerik Tercihleri ayarları kartı: tamamlanan maddeler ve saat/hatırlatma etiketi.
class ContentPreferencesCard extends StatelessWidget {
  const ContentPreferencesCard({
    super.key,
    required this.settings,
    required this.onShowCompletedChanged,
    required this.onShowTimeBadgeChanged,
  });

  final WidgetSettingsEntity settings;
  final ValueChanged<bool> onShowCompletedChanged;
  final ValueChanged<bool> onShowTimeBadgeChanged;

  @override
  Widget build(BuildContext context) {
    final secondaryColor = context.colorScheme.secondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppStrings.contentPreferencesTitle,
          style: context.textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.gutterMd),
        AppSurfaceCard(
          child: Column(
            children: [
              AppCheckboxTile(
                title: AppStrings.showCompletedTodosTitle,
                subtitle: AppStrings.showCompletedTodosSubtitle,
                value: settings.showCompletedTodos,
                activeColor: secondaryColor,
                onChanged: onShowCompletedChanged,
              ),
              const Divider(),
              AppCheckboxTile(
                title: AppStrings.showTimeBadgeTitle,
                subtitle: AppStrings.showTimeBadgeSubtitle,
                value: settings.showTimeBadge,
                activeColor: secondaryColor,
                onChanged: onShowTimeBadgeChanged,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
