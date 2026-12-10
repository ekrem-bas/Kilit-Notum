import 'package:kilit_not/core/constants/app_strings.dart';
import 'package:kilit_not/core/theme/app_radii.dart';
import 'package:kilit_not/core/theme/app_spacing.dart';
import 'package:kilit_not/core/theme/app_theme_extension.dart';
import 'package:kilit_not/core/widgets/app_icon_button.dart';
import 'package:kilit_not/core/widgets/app_surface_card.dart';
import 'package:material_ui/material_ui.dart';

/// Yapılacaklar kutusu ve madde işareti ekleme düğmeleri grubu.
class ToolbarListGroup extends StatelessWidget {
  const ToolbarListGroup({
    super.key,
    required this.onAddTodo,
    required this.onToggleBullet,
  });

  final VoidCallback onAddTodo;
  final VoidCallback onToggleBullet;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return AppSurfaceCard(
      borderRadius: AppRadii.borderXl,
      backgroundColor: colorScheme.surfaceContainer,
      padding: const EdgeInsets.all(AppSpacing.gutterXs),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIconButton(
            icon: Icons.check_box_outlined,
            tooltip: AppStrings.addTodo,
            iconColor: colorScheme.secondary,
            onPressed: onAddTodo,
          ),
          const SizedBox(width: AppSpacing.gutterXs),
          AppIconButton(
            icon: Icons.format_list_bulleted_rounded,
            tooltip: AppStrings.bulletList,
            onPressed: onToggleBullet,
          ),
        ],
      ),
    );
  }
}
