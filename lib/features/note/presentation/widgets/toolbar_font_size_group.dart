import 'package:kilit_notum/core/constants/app_strings.dart';
import 'package:kilit_notum/core/constants/editor_constants.dart';
import 'package:kilit_notum/core/theme/app_radii.dart';
import 'package:kilit_notum/core/theme/app_spacing.dart';
import 'package:kilit_notum/core/theme/app_theme_extension.dart';
import 'package:kilit_notum/core/widgets/app_icon_button.dart';
import 'package:kilit_notum/core/widgets/app_surface_card.dart';
import 'package:material_ui/material_ui.dart';

/// Yazı boyutunu küçültme ve büyütme düğmeleri grubu.
class ToolbarFontSizeGroup extends StatelessWidget {
  const ToolbarFontSizeGroup({
    super.key,
    required this.fontSize,
    required this.onDecrease,
    required this.onIncrease,
  });

  final double fontSize;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    final canDecrease = fontSize > EditorConstants.minFontSize;
    final canIncrease = fontSize < EditorConstants.maxFontSize;

    return AppSurfaceCard(
      borderRadius: AppRadii.borderXl,
      backgroundColor: context.colorScheme.surfaceContainer,
      padding: const EdgeInsets.all(AppSpacing.gutterXs),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIconButton(
            icon: Icons.text_decrease_rounded,
            iconSize: 18,
            tooltip: AppStrings.decreaseFont,
            onPressed: canDecrease ? onDecrease : null,
          ),
          const SizedBox(width: AppSpacing.gutterXs),
          AppIconButton(
            icon: Icons.text_increase_rounded,
            iconSize: 18,
            tooltip: AppStrings.increaseFont,
            onPressed: canIncrease ? onIncrease : null,
          ),
        ],
      ),
    );
  }
}
