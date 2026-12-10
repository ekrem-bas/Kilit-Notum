import 'package:kilit_notum/core/theme/app_motion.dart';
import 'package:kilit_notum/core/theme/app_spacing.dart';
import 'package:kilit_notum/core/theme/app_theme_extension.dart';
import 'package:material_ui/material_ui.dart';

/// Ayarlar ve tercih kartlarında kullanılan başlık, alt başlık ve onay kutusu satırı.
class AppCheckboxTile extends StatelessWidget {
  const AppCheckboxTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.activeColor,
    this.enabled = true,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Color? activeColor;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    final isEnabled = enabled && onChanged != null;

    return InkWell(
      onTap: isEnabled ? () => onChanged!(!value) : null,
      child: AnimatedOpacity(
        opacity: isEnabled ? 1.0 : 0.42,
        duration: AppMotion.stateChange,
        curve: AppMotion.stateChangeCurve,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.gutterLg),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: textTheme.bodyLarge),
                    const SizedBox(height: AppSpacing.gutterXs),
                    Text(subtitle, style: textTheme.labelSmall),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.gutterMd),
              Checkbox(
                value: value,
                activeColor: activeColor ?? colorScheme.primary,
                onChanged: isEnabled
                    ? (checked) {
                        if (checked != null) onChanged!(checked);
                      }
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
