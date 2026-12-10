import 'package:kilit_not/core/constants/app_strings.dart';
import 'package:kilit_not/core/theme/app_spacing.dart';
import 'package:kilit_not/core/theme/app_theme_extension.dart';
import 'package:kilit_not/core/widgets/app_icon_button.dart';
import 'package:kilit_not/core/widgets/app_logo_badge.dart';
import 'package:kilit_not/core/widgets/app_primary_button.dart';
import 'package:material_ui/material_ui.dart';

/// Ana ekranın sabit üst çubuğu: logo, durum bilgisi, önizleme/ayarlar ve Kaydet butonu.
class NoteAppBar extends StatelessWidget {
  const NoteAppBar({
    super.key,
    required this.statusLabel,
    required this.canSave,
    required this.showSaveFeedback,
    required this.onSave,
    required this.onOpenLockPreview,
    required this.onOpenSettings,
  });

  final String statusLabel;
  final bool canSave;
  final bool showSaveFeedback;
  final VoidCallback onSave;
  final VoidCallback onOpenLockPreview;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;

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
              const AppLogoBadge(size: 36),
              const SizedBox(width: AppSpacing.gutterMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppStrings.appName,
                      style: textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      statusLabel,
                      style: textTheme.labelSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              AppIconButton(
                icon: Icons.lock_outline_rounded,
                tooltip: AppStrings.lockPreviewTooltip,
                onPressed: onOpenLockPreview,
              ),
              AppIconButton(
                icon: Icons.tune_rounded,
                tooltip: AppStrings.widgetSettingsTooltip,
                onPressed: onOpenSettings,
              ),
              const SizedBox(width: AppSpacing.gutterXs),
              AppPrimaryButton(
                icon: Icons.check_rounded,
                label: showSaveFeedback ? AppStrings.saved : AppStrings.save,
                onPressed: canSave ? onSave : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
