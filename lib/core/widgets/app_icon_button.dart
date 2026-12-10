import 'package:kilit_not/core/theme/app_motion.dart';
import 'package:kilit_not/core/theme/app_radii.dart';
import 'package:kilit_not/core/theme/app_theme_extension.dart';
import 'package:material_ui/material_ui.dart';

/// Araç çubuğu ve AppBar için 36x36px boyutlu, 100ms tepkili ikon butonu.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.isActive = false,
    this.iconColor,
    this.iconSize = 20,
    this.size = 36,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool isActive;
  final Color? iconColor;
  final double iconSize;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final kilitTheme = context.kilitTheme;

    final resolvedBackground = isActive
        ? kilitTheme.activeToolSurface
        : Colors.transparent;
    final resolvedForeground = isActive
        ? colorScheme.primary
        : (iconColor ?? colorScheme.onSurface);

    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          canRequestFocus: false,
          onTap: onPressed,
          borderRadius: AppRadii.borderMd,
          child: AnimatedContainer(
            duration: AppMotion.stateChange,
            curve: AppMotion.stateChangeCurve,
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: resolvedBackground,
              borderRadius: AppRadii.borderMd,
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: iconSize,
              color: onPressed == null
                  ? colorScheme.onSurfaceVariant.withValues(alpha: 0.45)
                  : resolvedForeground,
            ),
          ),
        ),
      ),
    );
  }
}
