import 'package:kilit_notum/core/constants/app_strings.dart';
import 'package:kilit_notum/core/theme/app_radii.dart';
import 'package:kilit_notum/core/theme/app_spacing.dart';
import 'package:kilit_notum/core/theme/app_theme_extension.dart';
import 'package:kilit_notum/core/widgets/app_outlined_pill_button.dart';
import 'package:material_ui/material_ui.dart';

/// Not ve yapılacaklar listesi boşken gösterilen yönlendirme kartı.
class NoteEmptyStateView extends StatelessWidget {
  const NoteEmptyStateView({
    super.key,
    required this.onStartWithTodo,
  });

  final VoidCallback onStartWithTodo;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.section),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainer,
                  borderRadius: AppRadii.borderXl,
                  border: Border.all(
                    color: colorScheme.outlineVariant,
                    width: AppSpacing.borderWidth,
                  ),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.edit_note_rounded,
                  size: 32,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.gutterLg),
              Text(
                AppStrings.emptyStateTitle,
                style: textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.gutterXs),
              Text(
                AppStrings.emptyStateDescription,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.gutterLg),
              AppOutlinedPillButton(
                icon: Icons.check_box_outlined,
                label: AppStrings.startWithTodo,
                onPressed: onStartWithTodo,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
