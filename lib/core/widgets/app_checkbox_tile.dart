import 'package:kilit_not/core/theme/app_spacing.dart';
import 'package:kilit_not/core/theme/app_theme_extension.dart';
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
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;

    return InkWell(
      onTap: () => onChanged(!value),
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
              onChanged: (checked) {
                if (checked != null) onChanged(checked);
              },
            ),
          ],
        ),
      ),
    );
  }
}
