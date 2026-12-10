import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Outfit, Work Sans ve Fira Code fontlarıyla merkezi tipografi ölçeği.
abstract final class AppTypography {
  static TextTheme buildTextTheme(ColorScheme colorScheme) {
    final onSurface = colorScheme.onSurface;
    final onSurfaceVariant = colorScheme.onSurfaceVariant;

    return TextTheme(
      displayLarge: GoogleFonts.outfit(
        fontSize: 48,
        fontWeight: FontWeight.w700,
        height: 54 / 48,
        letterSpacing: -0.5,
        color: onSurface,
      ),
      headlineLarge: GoogleFonts.outfit(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        height: 34 / 28,
        letterSpacing: -0.2,
        color: onSurface,
      ),
      headlineMedium: GoogleFonts.outfit(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        height: 28 / 22,
        letterSpacing: -0.1,
        color: onSurface,
      ),
      titleMedium: GoogleFonts.outfit(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 24 / 18,
        letterSpacing: 0,
        color: onSurface,
      ),
      bodyLarge: GoogleFonts.workSans(
        fontSize: 17,
        fontWeight: FontWeight.w400,
        height: 26 / 17,
        letterSpacing: 0,
        color: onSurface,
      ),
      bodyMedium: GoogleFonts.workSans(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 22 / 15,
        letterSpacing: 0,
        color: onSurface,
      ),
      labelLarge: GoogleFonts.workSans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 20 / 14,
        letterSpacing: 0.1,
        color: onSurface,
      ),
      labelSmall: GoogleFonts.workSans(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 16 / 12,
        letterSpacing: 0.2,
        color: onSurfaceVariant,
      ),
    );
  }

  /// Kilit ekranı saati ve splash başlığı için mobil display stili (`display-lg-mobile`).
  static TextStyle displayMobile(Color color) {
    return GoogleFonts.outfit(
      fontSize: 32,
      fontWeight: FontWeight.w700,
      height: 38 / 32,
      letterSpacing: -0.25,
      color: color,
    );
  }

  /// Saat rozeti ve font boyutu etiketi için monospace stil (`mono-sm`).
  static TextStyle monoSmall(Color color) {
    return GoogleFonts.firaCode(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      height: 16 / 12,
      letterSpacing: 0,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}
