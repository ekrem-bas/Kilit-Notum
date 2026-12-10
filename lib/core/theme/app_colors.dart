import 'package:material_ui/material_ui.dart';

/// KilitNot Warm Paper & Terracotta tasarım sisteminin tüm renk tokenları.
abstract final class AppColors {
  // Açık tema mürekkep ve vurgu renkleri
  static const Color inkCharcoal = Color(0xFF1C1C18);
  static const Color inkTerracotta = Color(0xFFB84A2E);
  static const Color inkForest = Color(0xFF2C694E);
  static const Color inkOcean = Color(0xFF005E6E);

  static const Color highlightAmber = Color(0xFFFDE68A);
  static const Color highlightMint = Color(0xFFD1FAE5);
  static const Color highlightBlush = Color(0xFFFFE4E6);

  // Koyu tema mürekkep ve vurgu renkleri
  static const Color inkCreamDark = Color(0xFFE6E2DC);
  static const Color inkTerracottaDark = Color(0xFFFFB4A2);
  static const Color inkForestDark = Color(0xFF95D4B3);
  static const Color inkOceanDark = Color(0xFF7CD3EA);

  static const Color highlightAmberDark = Color(0xFF5A4A1C);
  static const Color highlightMintDark = Color(0xFF174534);
  static const Color highlightBlushDark = Color(0xFF5C2830);

  // Aktif araç çubuğu düğmesi arka planı (surface-variant)
  static const Color lightSurfaceVariant = Color(0xFFFBDCD4);
  static const Color darkSurfaceVariant = Color(0xFF57423D);

  static const ColorScheme lightColorScheme = ColorScheme.light(
    primary: Color(0xFF973319),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFB84A2E),
    onPrimaryContainer: Color(0xFFFFECE8),
    secondary: Color(0xFF2C694E),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFAEEECB),
    onSecondaryContainer: Color(0xFF316E52),
    tertiary: Color(0xFF005E6E),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFF00788D),
    onTertiaryContainer: Color(0xFFD8F6FF),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF93000A),
    surface: Color(0xFFFDF9F3),
    surfaceDim: Color(0xFFDDDAD4),
    surfaceBright: Color(0xFFFDF9F3),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF7F3ED),
    surfaceContainer: Color(0xFFF1EDE7),
    surfaceContainerHigh: Color(0xFFEBE8E2),
    surfaceContainerHighest: Color(0xFFE6E2DC),
    onSurface: Color(0xFF1C1C18),
    onSurfaceVariant: Color(0xFF57423D),
    outline: Color(0xFF8B716B),
    outlineVariant: Color(0xFFDEC0B9),
    inverseSurface: Color(0xFF31302D),
    onInverseSurface: Color(0xFFF4F0EA),
    inversePrimary: Color(0xFFFFB4A2),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
  );

  static const ColorScheme darkColorScheme = ColorScheme.dark(
    primary: Color(0xFFFFB4A2),
    onPrimary: Color(0xFF611200),
    primaryContainer: Color(0xFFB84A2E),
    onPrimaryContainer: Color(0xFFFFECE8),
    secondary: Color(0xFF95D4B3),
    onSecondary: Color(0xFF003824),
    secondaryContainer: Color(0xFF12533A),
    onSecondaryContainer: Color(0xFF87C6A5),
    tertiary: Color(0xFF7CD3EA),
    onTertiary: Color(0xFF003640),
    tertiaryContainer: Color(0xFF00788D),
    onTertiaryContainer: Color(0xFFD8F6FF),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF141310),
    surfaceDim: Color(0xFF141310),
    surfaceBright: Color(0xFF3A3935),
    surfaceContainerLowest: Color(0xFF0F0E0B),
    surfaceContainerLow: Color(0xFF1C1C18),
    surfaceContainer: Color(0xFF20201C),
    surfaceContainerHigh: Color(0xFF2B2A26),
    surfaceContainerHighest: Color(0xFF363531),
    onSurface: Color(0xFFE6E2DC),
    onSurfaceVariant: Color(0xFFDEC0B9),
    outline: Color(0xFFA68B84),
    outlineVariant: Color(0xFF57423D),
    inverseSurface: Color(0xFFE6E2DC),
    onInverseSurface: Color(0xFF31302D),
    inversePrimary: Color(0xFFA43C21),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
  );
}
