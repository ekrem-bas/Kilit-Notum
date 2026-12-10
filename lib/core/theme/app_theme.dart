import 'package:kilit_not/core/theme/app_colors.dart';
import 'package:kilit_not/core/theme/app_radii.dart';
import 'package:kilit_not/core/theme/app_spacing.dart';
import 'package:kilit_not/core/theme/app_theme_extension.dart';
import 'package:kilit_not/core/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// Uygulama genelindeki tek merkezi tema yapılandırması.
abstract final class AppTheme {
  static ThemeData get light => _buildTheme(
        colorScheme: AppColors.lightColorScheme,
        extension: KilitNotThemeExtension.light,
      );

  static ThemeData get dark => _buildTheme(
        colorScheme: AppColors.darkColorScheme,
        extension: KilitNotThemeExtension.dark,
      );

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required KilitNotThemeExtension extension,
  }) {
    final textTheme = AppTypography.buildTextTheme(colorScheme);

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      textTheme: textTheme,
      extensions: [extension],
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: AppSpacing.borderWidth,
        space: AppSpacing.borderWidth,
      ),
      checkboxTheme: CheckboxThemeData(
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.borderSm),
        side: WidgetStateBorderSide.resolveWith((states) {
          final borderColor = states.contains(WidgetState.disabled)
              ? colorScheme.outlineVariant
              : colorScheme.outline;
          return BorderSide(
            color: borderColor,
            width: AppSpacing.borderWidth,
          );
        }),
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return colorScheme.surfaceContainerHigh;
          }
          if (states.contains(WidgetState.selected)) {
            return colorScheme.secondary;
          }
          return colorScheme.surfaceContainerLowest;
        }),
        checkColor: WidgetStatePropertyAll(colorScheme.onSecondary),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: colorScheme.primary,
        inactiveTrackColor: colorScheme.surfaceContainerHighest,
        thumbColor: colorScheme.primary,
        disabledActiveTrackColor: colorScheme.outlineVariant,
        disabledInactiveTrackColor: colorScheme.surfaceContainerHigh,
        disabledThumbColor: colorScheme.outlineVariant,
        overlayColor: colorScheme.primary.withValues(alpha: 0.12),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colorScheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.borderXl,
          side: BorderSide(
            color: colorScheme.outlineVariant,
            width: AppSpacing.borderWidth,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          disabledBackgroundColor: colorScheme.surfaceContainerHighest,
          disabledForegroundColor: colorScheme.onSurfaceVariant,
          shape: const RoundedRectangleBorder(borderRadius: AppRadii.borderFull),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutterLg,
            vertical: AppSpacing.gutterSm,
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          elevation: 0,
          backgroundColor: colorScheme.surfaceContainer,
          foregroundColor: colorScheme.onSurface,
          side: BorderSide(
            color: colorScheme.outlineVariant,
            width: AppSpacing.borderWidth,
          ),
          shape: const RoundedRectangleBorder(borderRadius: AppRadii.borderFull),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutterLg,
            vertical: AppSpacing.gutterSm,
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        isDense: true,
        contentPadding: EdgeInsets.zero,
      ),
    );
  }
}
