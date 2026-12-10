import 'package:kilit_notum/core/constants/app_strings.dart';
import 'package:kilit_notum/core/theme/app_radii.dart';
import 'package:kilit_notum/core/theme/app_spacing.dart';
import 'package:kilit_notum/core/theme/app_theme_extension.dart';
import 'package:kilit_notum/core/widgets/app_icon_button.dart';
import 'package:kilit_notum/core/widgets/app_surface_card.dart';
import 'package:kilit_notum/features/note/domain/entities/styled_segment_entity.dart';
import 'package:material_ui/material_ui.dart';

/// Kalın, italik, altı çizili ve üstü çizili metin biçimlendirme grubu.
class ToolbarTextStyleGroup extends StatelessWidget {
  const ToolbarTextStyleGroup({
    super.key,
    required this.activeStyle,
    required this.onToggleBold,
    required this.onToggleItalic,
    required this.onToggleUnderline,
    required this.onToggleStrikethrough,
  });

  final SegmentStyle activeStyle;
  final VoidCallback onToggleBold;
  final VoidCallback onToggleItalic;
  final VoidCallback onToggleUnderline;
  final VoidCallback onToggleStrikethrough;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      borderRadius: AppRadii.borderXl,
      backgroundColor: context.colorScheme.surfaceContainer,
      padding: const EdgeInsets.all(AppSpacing.gutterXs),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIconButton(
            icon: Icons.format_bold_rounded,
            tooltip: AppStrings.bold,
            isActive: activeStyle.isBold,
            onPressed: onToggleBold,
          ),
          const SizedBox(width: AppSpacing.gutterXs),
          AppIconButton(
            icon: Icons.format_italic_rounded,
            tooltip: AppStrings.italic,
            isActive: activeStyle.isItalic,
            onPressed: onToggleItalic,
          ),
          const SizedBox(width: AppSpacing.gutterXs),
          AppIconButton(
            icon: Icons.format_underlined_rounded,
            tooltip: AppStrings.underline,
            isActive: activeStyle.isUnderline,
            onPressed: onToggleUnderline,
          ),
          const SizedBox(width: AppSpacing.gutterXs),
          AppIconButton(
            icon: Icons.strikethrough_s_rounded,
            tooltip: AppStrings.strikethrough,
            isActive: activeStyle.isStrikethrough,
            onPressed: onToggleStrikethrough,
          ),
        ],
      ),
    );
  }
}
