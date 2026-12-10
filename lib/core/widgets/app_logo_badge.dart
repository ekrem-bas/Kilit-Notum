import 'package:kilit_notum/core/constants/app_strings.dart';
import 'package:kilit_notum/core/theme/app_radii.dart';
import 'package:kilit_notum/core/theme/app_theme_extension.dart';
import 'package:material_ui/material_ui.dart';

/// KilitNot uygulama ikonunu yuvarlatılmış çerçeve içinde gösterir.
class AppLogoBadge extends StatelessWidget {
  const AppLogoBadge({
    super.key,
    this.size = 36,
    this.borderRadius = AppRadii.borderMd,
  });

  final double size;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerLow,
        borderRadius: borderRadius,
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        AppStrings.appIconAsset,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Icon(
          Icons.lock_outline_rounded,
          size: size * 0.5,
          color: context.colorScheme.primary,
        ),
      ),
    );
  }
}
