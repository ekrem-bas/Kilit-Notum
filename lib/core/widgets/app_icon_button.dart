import 'package:kilit_notum/core/theme/app_motion.dart';
import 'package:kilit_notum/core/theme/app_radii.dart';
import 'package:kilit_notum/core/theme/app_theme_extension.dart';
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
    this.activeBackgroundColor,
    this.activeForegroundColor,
    this.activeBorderColor,
    this.iconSize = 20,
    this.size = 36,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool isActive;
  final Color? iconColor;
  final Color? activeBackgroundColor;
  final Color? activeForegroundColor;
  final Color? activeBorderColor;
  final double iconSize;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final kilitTheme = context.kilitTheme;

    final resolvedBackground = isActive
        ? (activeBackgroundColor ?? kilitTheme.activeToolSurface)
        : Colors.transparent;
    final resolvedForeground = isActive
        ? (activeForegroundColor ?? colorScheme.primary)
        : (iconColor ?? colorScheme.onSurface);
    final resolvedBorderColor = isActive
        ? (activeBorderColor ?? activeForegroundColor ?? colorScheme.primary)
        : Colors.transparent;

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
              border: Border.all(
                color: resolvedBorderColor,
                width: 1.5,
              ),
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
