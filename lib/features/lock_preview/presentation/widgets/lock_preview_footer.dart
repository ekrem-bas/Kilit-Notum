import 'package:kilit_notum/core/constants/app_strings.dart';
import 'package:kilit_notum/core/theme/app_radii.dart';
import 'package:kilit_notum/core/theme/app_spacing.dart';
import 'package:kilit_notum/core/theme/app_theme_extension.dart';
import 'package:kilit_notum/core/widgets/app_outlined_pill_button.dart';
import 'package:material_ui/material_ui.dart';

/// Kilit ekranı önizlemesinin alt bölümündeki şeffaflık anahtarı ve kilit ekranı çerçeve ikonları.
class LockPreviewFooter extends StatelessWidget {
  const LockPreviewFooter({
    super.key,
    required this.isTransparent,
    required this.onToggleTransparency,
  });

  final bool isTransparent;
  final VoidCallback onToggleTransparency;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final pillBg = isDark
        ? colorScheme.surfaceContainer.withValues(alpha: 0.9)
        : colorScheme.surfaceContainerLowest.withValues(alpha: 0.85);
    final circleBg = isDark
        ? colorScheme.surfaceContainer.withValues(alpha: 0.7)
        : colorScheme.inverseSurface.withValues(alpha: 0.5);
    final circleBorder = isDark
        ? colorScheme.outlineVariant
        : colorScheme.onPrimary.withValues(alpha: 0.2);
    final circleIconColor = isDark
        ? colorScheme.onSurface
        : colorScheme.onPrimary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppOutlinedPillButton(
          icon: Icons.layers_outlined,
          iconColor: colorScheme.primary,
          backgroundColor: pillBg,
          label: isTransparent
              ? AppStrings.transparentOn
              : AppStrings.transparentOff,
          onPressed: onToggleTransparency,
        ),
        const SizedBox(height: AppSpacing.gutterLg),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutterSm),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _LockCircleAction(
                icon: Icons.flashlight_on_outlined,
                backgroundColor: circleBg,
                borderColor: circleBorder,
                iconColor: circleIconColor,
              ),
              Container(
                width: 128,
                height: 4,
                decoration: BoxDecoration(
                  color: circleIconColor.withValues(alpha: 0.55),
                  borderRadius: AppRadii.borderFull,
                ),
              ),
              _LockCircleAction(
                icon: Icons.photo_camera_outlined,
                backgroundColor: circleBg,
                borderColor: circleBorder,
                iconColor: circleIconColor,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LockCircleAction extends StatelessWidget {
  const _LockCircleAction({
    required this.icon,
    required this.backgroundColor,
    required this.borderColor,
    required this.iconColor,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color borderColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
        border: Border.all(
          color: borderColor,
          width: AppSpacing.borderWidth,
        ),
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: 20, color: iconColor),
    );
  }
}
