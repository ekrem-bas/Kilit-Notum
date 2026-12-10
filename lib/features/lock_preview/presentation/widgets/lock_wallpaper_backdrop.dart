import 'package:kilit_notum/core/theme/app_theme_extension.dart';
import 'package:material_ui/material_ui.dart';

/// Kilit ekranı önizlemelerinde kullanılan çevrimdışı, tema duyarlı duvar kağıdı arka planı.
class LockWallpaperBackdrop extends StatelessWidget {
  const LockWallpaperBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final kilitTheme = context.kilitTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final gradientColors = isDark
        ? [
            colorScheme.surfaceContainerLowest,
            kilitTheme.inkOcean.withValues(alpha: 0.35),
            colorScheme.surfaceContainer,
          ]
        : [
            colorScheme.primaryContainer.withValues(alpha: 0.78),
            colorScheme.tertiary.withValues(alpha: 0.55),
            colorScheme.inverseSurface.withValues(alpha: 0.85),
          ];

    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(
          color: isDark
              ? colorScheme.surfaceContainerLowest
              : colorScheme.inverseSurface,
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradientColors,
            ),
          ),
        ),
        Positioned(
          top: -60,
          right: -40,
          child: Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colorScheme.primary.withValues(
                alpha: isDark ? 0.16 : 0.24,
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -50,
          left: -30,
          child: Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colorScheme.secondary.withValues(
                alpha: isDark ? 0.14 : 0.22,
              ),
            ),
          ),
        ),
        ColoredBox(
          color: isDark
              ? colorScheme.surfaceContainerLowest.withValues(alpha: 0.55)
              : colorScheme.inverseSurface.withValues(alpha: 0.35),
        ),
      ],
    );
  }
}
