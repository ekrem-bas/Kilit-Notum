import 'package:kilit_notum/core/constants/app_strings.dart';
import 'package:kilit_notum/core/theme/app_radii.dart';
import 'package:kilit_notum/core/theme/app_spacing.dart';
import 'package:kilit_notum/core/theme/app_theme_extension.dart';
import 'package:kilit_notum/core/widgets/app_icon_button.dart';
import 'package:kilit_notum/core/widgets/app_surface_card.dart';
import 'package:kilit_notum/features/note/domain/entities/note_text_alignment.dart';
import 'package:material_ui/material_ui.dart';

/// Hizalama (sola / ortala) ve biçimi temizleme düğmeleri grubu.
class ToolbarAlignmentGroup extends StatelessWidget {
  const ToolbarAlignmentGroup({
    super.key,
    required this.alignment,
    required this.onAlignmentChanged,
    required this.onClearFormatting,
  });

  final NoteTextAlignment alignment;
  final ValueChanged<NoteTextAlignment> onAlignmentChanged;
  final VoidCallback onClearFormatting;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return AppSurfaceCard(
      borderRadius: AppRadii.borderXl,
      backgroundColor: colorScheme.surfaceContainer,
      padding: const EdgeInsets.all(AppSpacing.gutterXs),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIconButton(
            icon: Icons.format_align_left_rounded,
            tooltip: AppStrings.alignLeft,
            isActive: alignment == NoteTextAlignment.left,
            onPressed: () => onAlignmentChanged(NoteTextAlignment.left),
          ),
          const SizedBox(width: AppSpacing.gutterXs),
          AppIconButton(
            icon: Icons.format_align_center_rounded,
            tooltip: AppStrings.alignCenter,
            isActive: alignment == NoteTextAlignment.center,
            onPressed: () => onAlignmentChanged(NoteTextAlignment.center),
          ),
          const SizedBox(width: AppSpacing.gutterXs),
          AppIconButton(
            icon: Icons.format_clear_rounded,
            tooltip: AppStrings.clearFormat,
            iconColor: colorScheme.onSurfaceVariant,
            onPressed: onClearFormatting,
          ),
        ],
      ),
    );
  }
}
