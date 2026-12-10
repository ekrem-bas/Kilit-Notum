import 'package:kilit_notum/core/constants/app_strings.dart';
import 'package:kilit_notum/core/theme/app_spacing.dart';
import 'package:kilit_notum/core/theme/app_theme_extension.dart';
import 'package:kilit_notum/core/widgets/app_icon_button.dart';
import 'package:kilit_notum/core/widgets/app_primary_button.dart';
import 'package:material_ui/material_ui.dart';

/// Widget Ayarları sayfasının sabit üst çubuğu.
class SettingsAppBar extends StatelessWidget {
  const SettingsAppBar({
    super.key,
    required this.isSaving,
    required this.onBack,
    required this.onApply,
  });

  final bool isSaving;
  final VoidCallback onBack;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: colorScheme.outlineVariant,
            width: AppSpacing.borderWidth,
          ),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pageMargin,
            vertical: AppSpacing.gutterMd,
          ),
          child: Row(
            children: [
              AppIconButton(
                icon: Icons.arrow_back_rounded,
                tooltip: AppStrings.backTooltip,
                onPressed: onBack,
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Expanded(
                child: Text(
                  AppStrings.widgetSettingsTitle,
                  style: context.textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              AppPrimaryButton(
                label: AppStrings.apply,
                onPressed: isSaving ? null : onApply,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
