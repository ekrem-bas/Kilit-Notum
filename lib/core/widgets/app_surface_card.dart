import 'package:kilit_notum/core/theme/app_radii.dart';
import 'package:kilit_notum/core/theme/app_spacing.dart';
import 'package:kilit_notum/core/theme/app_theme_extension.dart';
import 'package:material_ui/material_ui.dart';

/// Crisp Pill & Paper yaklaşımına uygun gölgesiz, ince kenarlıklı yüzey kartı.
class AppSurfaceCard extends StatelessWidget {
  const AppSurfaceCard({
    super.key,
    required this.child,
    this.padding,
    this.backgroundColor,
    this.borderRadius = AppRadii.borderXl,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? context.colorScheme.surfaceContainerLow,
        borderRadius: borderRadius,
        border: Border.all(
          color: context.colorScheme.outlineVariant,
          width: AppSpacing.borderWidth,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}
