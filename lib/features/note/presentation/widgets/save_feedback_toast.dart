import 'package:kilit_notum/core/constants/app_strings.dart';
import 'package:kilit_notum/core/theme/app_motion.dart';
import 'package:kilit_notum/core/theme/app_radii.dart';
import 'package:kilit_notum/core/theme/app_spacing.dart';
import 'package:kilit_notum/core/theme/app_theme_extension.dart';
import 'package:material_ui/material_ui.dart';

/// Kaydetme sonrası editörün alt kısmında beliren ters yüzeyli onay bildirimi.
class SaveFeedbackToast extends StatelessWidget {
  const SaveFeedbackToast({
    super.key,
    required this.visible,
  });

  final bool visible;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedSlide(
        offset: visible ? Offset.zero : const Offset(0, 0.25),
        duration: visible ? AppMotion.surfaceEnter : AppMotion.surfaceExit,
        curve: visible
            ? AppMotion.surfaceEnterCurve
            : AppMotion.surfaceExitCurve,
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: visible ? AppMotion.surfaceEnter : AppMotion.surfaceExit,
          curve: visible
              ? AppMotion.surfaceEnterCurve
              : AppMotion.surfaceExitCurve,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.gutterLg,
              vertical: AppSpacing.gutterSm,
            ),
            decoration: BoxDecoration(
              color: colorScheme.inverseSurface,
              borderRadius: AppRadii.borderFull,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  size: 18,
                  color: colorScheme.inversePrimary,
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                Text(
                  AppStrings.saveToastMessage,
                  style: context.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onInverseSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
