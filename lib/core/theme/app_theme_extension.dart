import 'package:kilit_notum/core/theme/app_colors.dart';
import 'package:kilit_notum/core/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// Standart ColorScheme dışında kalan KilitNot özel tema tokenları.
class KilitNotThemeExtension extends ThemeExtension<KilitNotThemeExtension> {
  const KilitNotThemeExtension({
    required this.inkDefault,
    required this.inkTerracotta,
    required this.inkForest,
    required this.inkOcean,
    required this.highlightAmber,
    required this.highlightMint,
    required this.highlightBlush,
    required this.activeToolSurface,
    required this.monoSmall,
    required this.displayMobile,
  });

  final Color inkDefault;
  final Color inkTerracotta;
  final Color inkForest;
  final Color inkOcean;
  final Color highlightAmber;
  final Color highlightMint;
  final Color highlightBlush;
  final Color activeToolSurface;
  final TextStyle monoSmall;
  final TextStyle displayMobile;

  static final KilitNotThemeExtension light = KilitNotThemeExtension(
    inkDefault: AppColors.inkCharcoal,
    inkTerracotta: AppColors.inkTerracotta,
    inkForest: AppColors.inkForest,
    inkOcean: AppColors.inkOcean,
    highlightAmber: AppColors.highlightAmber,
    highlightMint: AppColors.highlightMint,
    highlightBlush: AppColors.highlightBlush,
    activeToolSurface: AppColors.lightSurfaceVariant,
    monoSmall: AppTypography.monoSmall(
      AppColors.lightColorScheme.onSurfaceVariant,
    ),
    displayMobile: AppTypography.displayMobile(
      AppColors.lightColorScheme.onSurface,
    ),
  );

  static final KilitNotThemeExtension dark = KilitNotThemeExtension(
    inkDefault: AppColors.inkCreamDark,
    inkTerracotta: AppColors.inkTerracottaDark,
    inkForest: AppColors.inkForestDark,
    inkOcean: AppColors.inkOceanDark,
    highlightAmber: AppColors.highlightAmberDark,
    highlightMint: AppColors.highlightMintDark,
    highlightBlush: AppColors.highlightBlushDark,
    activeToolSurface: AppColors.darkSurfaceVariant,
    monoSmall: AppTypography.monoSmall(
      AppColors.darkColorScheme.onSurfaceVariant,
    ),
    displayMobile: AppTypography.displayMobile(
      AppColors.darkColorScheme.onSurface,
    ),
  );

  @override
  KilitNotThemeExtension copyWith({
    Color? inkDefault,
    Color? inkTerracotta,
    Color? inkForest,
    Color? inkOcean,
    Color? highlightAmber,
    Color? highlightMint,
    Color? highlightBlush,
    Color? activeToolSurface,
    TextStyle? monoSmall,
    TextStyle? displayMobile,
  }) {
    return KilitNotThemeExtension(
      inkDefault: inkDefault ?? this.inkDefault,
      inkTerracotta: inkTerracotta ?? this.inkTerracotta,
      inkForest: inkForest ?? this.inkForest,
      inkOcean: inkOcean ?? this.inkOcean,
      highlightAmber: highlightAmber ?? this.highlightAmber,
      highlightMint: highlightMint ?? this.highlightMint,
      highlightBlush: highlightBlush ?? this.highlightBlush,
      activeToolSurface: activeToolSurface ?? this.activeToolSurface,
      monoSmall: monoSmall ?? this.monoSmall,
      displayMobile: displayMobile ?? this.displayMobile,
    );
  }

  @override
  KilitNotThemeExtension lerp(
    covariant ThemeExtension<KilitNotThemeExtension>? other,
    double t,
  ) {
    if (other is! KilitNotThemeExtension) return this;
    return KilitNotThemeExtension(
      inkDefault: Color.lerp(inkDefault, other.inkDefault, t)!,
      inkTerracotta: Color.lerp(inkTerracotta, other.inkTerracotta, t)!,
      inkForest: Color.lerp(inkForest, other.inkForest, t)!,
      inkOcean: Color.lerp(inkOcean, other.inkOcean, t)!,
      highlightAmber: Color.lerp(highlightAmber, other.highlightAmber, t)!,
      highlightMint: Color.lerp(highlightMint, other.highlightMint, t)!,
      highlightBlush: Color.lerp(highlightBlush, other.highlightBlush, t)!,
      activeToolSurface: Color.lerp(
        activeToolSurface,
        other.activeToolSurface,
        t,
      )!,
      monoSmall: TextStyle.lerp(monoSmall, other.monoSmall, t)!,
      displayMobile: TextStyle.lerp(displayMobile, other.displayMobile, t)!,
    );
  }
}

/// BuildContext üzerinden tema tokenlarına kısa erişim.
extension KilitNotThemeContext on BuildContext {
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
  KilitNotThemeExtension get kilitTheme =>
      Theme.of(this).extension<KilitNotThemeExtension>()!;
}
