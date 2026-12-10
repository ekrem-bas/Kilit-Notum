import 'package:kilit_notum/core/theme/app_motion.dart';
import 'package:kilit_notum/core/theme/app_radii.dart';
import 'package:kilit_notum/core/theme/app_spacing.dart';
import 'package:kilit_notum/core/theme/app_theme_extension.dart';
import 'package:kilit_notum/core/widgets/app_surface_card.dart';
import 'package:kilit_notum/features/note/domain/entities/styled_segment_entity.dart';
import 'package:material_ui/material_ui.dart';

/// 4 mürekkep rengi ve 3 vurgu rengi seçicisi grubu.
class ToolbarColorGroup extends StatelessWidget {
  const ToolbarColorGroup({
    super.key,
    required this.activeInk,
    required this.activeHighlight,
    required this.onSelectInk,
    required this.onSelectHighlight,
  });

  final NoteInkColor activeInk;
  final NoteHighlightColor activeHighlight;
  final ValueChanged<NoteInkColor> onSelectInk;
  final ValueChanged<NoteHighlightColor> onSelectHighlight;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final kilitTheme = context.kilitTheme;

    final inkOptions = [
      (NoteInkColor.defaultInk, kilitTheme.inkDefault),
      (NoteInkColor.terracotta, kilitTheme.inkTerracotta),
      (NoteInkColor.forest, kilitTheme.inkForest),
      (NoteInkColor.ocean, kilitTheme.inkOcean),
    ];

    final highlightOptions = [
      (NoteHighlightColor.amber, kilitTheme.highlightAmber),
      (NoteHighlightColor.mint, kilitTheme.highlightMint),
      (NoteHighlightColor.blush, kilitTheme.highlightBlush),
    ];

    return AppSurfaceCard(
      borderRadius: AppRadii.borderXl,
      backgroundColor: colorScheme.surfaceContainer,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterMd,
        vertical: AppSpacing.gutterSm,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < inkOptions.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.gutterSm),
            _ColorSwatchButton(
              color: inkOptions[i].$2,
              isSelected: activeInk == inkOptions[i].$1,
              borderRadius: AppRadii.borderFull,
              onTap: () => onSelectInk(inkOptions[i].$1),
            ),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.gutterSm,
            ),
            child: SizedBox(
              width: AppSpacing.borderWidth,
              height: 20,
              child: DecoratedBox(
                decoration: BoxDecoration(color: colorScheme.outlineVariant),
              ),
            ),
          ),
          for (var i = 0; i < highlightOptions.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.gutterSm),
            _ColorSwatchButton(
              color: highlightOptions[i].$2,
              isSelected: activeHighlight == highlightOptions[i].$1,
              borderRadius: AppRadii.borderSm,
              onTap: () => onSelectHighlight(highlightOptions[i].$1),
            ),
          ],
        ],
      ),
    );
  }
}

class _ColorSwatchButton extends StatelessWidget {
  const _ColorSwatchButton({
    required this.color,
    required this.isSelected,
    required this.borderRadius,
    required this.onTap,
  });

  final Color color;
  final bool isSelected;
  final BorderRadius borderRadius;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        canRequestFocus: false,
        onTap: onTap,
        borderRadius: borderRadius,
        child: AnimatedContainer(
          duration: AppMotion.stateChange,
          curve: AppMotion.stateChangeCurve,
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: color,
            borderRadius: borderRadius,
            border: Border.all(
              color: isSelected
                  ? colorScheme.primary
                  : colorScheme.outlineVariant,
              width: isSelected ? 2 : AppSpacing.borderWidth,
            ),
          ),
        ),
      ),
    );
  }
}
