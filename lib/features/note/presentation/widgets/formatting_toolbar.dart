import 'package:kilit_notum/core/constants/app_strings.dart';
import 'package:kilit_notum/core/theme/app_spacing.dart';
import 'package:kilit_notum/core/theme/app_theme_extension.dart';
import 'package:kilit_notum/core/widgets/app_icon_button.dart';
import 'package:kilit_notum/features/note/domain/entities/note_text_alignment.dart';
import 'package:kilit_notum/features/note/domain/entities/styled_segment_entity.dart';
import 'package:kilit_notum/features/note/presentation/widgets/toolbar_alignment_group.dart';
import 'package:kilit_notum/features/note/presentation/widgets/toolbar_color_group.dart';
import 'package:kilit_notum/features/note/presentation/widgets/toolbar_font_size_group.dart';
import 'package:kilit_notum/features/note/presentation/widgets/toolbar_list_group.dart';
import 'package:kilit_notum/features/note/presentation/widgets/toolbar_text_style_group.dart';
import 'package:material_ui/material_ui.dart';

/// Editörün altındaki yatay kaydırılabilir metin biçimlendirme araç çubuğu.
class FormattingToolbar extends StatelessWidget {
  const FormattingToolbar({
    super.key,
    required this.fontSize,
    required this.activeStyle,
    required this.alignment,
    required this.isCheckboxActive,
    required this.isBulletActive,
    required this.onDecreaseFont,
    required this.onIncreaseFont,
    required this.onToggleBold,
    required this.onToggleItalic,
    required this.onToggleUnderline,
    required this.onToggleStrikethrough,
    required this.onAddTodo,
    required this.onToggleBullet,
    required this.onSelectInk,
    required this.onSelectHighlight,
    required this.onAlignmentChanged,
    required this.onClearFormatting,
    this.showKeyboardDismiss = false,
    this.onDismissKeyboard,
  });

  final double fontSize;
  final SegmentStyle activeStyle;
  final NoteTextAlignment alignment;
  final bool isCheckboxActive;
  final bool isBulletActive;
  final VoidCallback onDecreaseFont;
  final VoidCallback onIncreaseFont;
  final VoidCallback onToggleBold;
  final VoidCallback onToggleItalic;
  final VoidCallback onToggleUnderline;
  final VoidCallback onToggleStrikethrough;
  final VoidCallback onAddTodo;
  final VoidCallback onToggleBullet;
  final ValueChanged<NoteInkColor> onSelectInk;
  final ValueChanged<NoteHighlightColor> onSelectHighlight;
  final ValueChanged<NoteTextAlignment> onAlignmentChanged;
  final VoidCallback onClearFormatting;
  final bool showKeyboardDismiss;
  final VoidCallback? onDismissKeyboard;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        border: Border(
          top: BorderSide(
            color: colorScheme.outlineVariant,
            width: AppSpacing.borderWidth,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutterMd,
                  vertical: AppSpacing.gutterSm,
                ),
                child: Row(
                  children: [
                    ToolbarFontSizeGroup(
                      fontSize: fontSize,
                      onDecrease: onDecreaseFont,
                      onIncrease: onIncreaseFont,
                    ),
                    const SizedBox(width: AppSpacing.gutterSm),
                    ToolbarTextStyleGroup(
                      activeStyle: activeStyle,
                      onToggleBold: onToggleBold,
                      onToggleItalic: onToggleItalic,
                      onToggleUnderline: onToggleUnderline,
                      onToggleStrikethrough: onToggleStrikethrough,
                    ),
                    const SizedBox(width: AppSpacing.gutterSm),
                    ToolbarListGroup(
                      isCheckboxActive: isCheckboxActive,
                      isBulletActive: isBulletActive,
                      onAddTodo: onAddTodo,
                      onToggleBullet: onToggleBullet,
                    ),
                    const SizedBox(width: AppSpacing.gutterSm),
                    ToolbarColorGroup(
                      activeInk: activeStyle.inkColor,
                      activeHighlight: activeStyle.highlightColor,
                      onSelectInk: onSelectInk,
                      onSelectHighlight: onSelectHighlight,
                    ),
                    const SizedBox(width: AppSpacing.gutterSm),
                    ToolbarAlignmentGroup(
                      alignment: alignment,
                      onAlignmentChanged: onAlignmentChanged,
                      onClearFormatting: onClearFormatting,
                    ),
                  ],
                ),
              ),
            ),
            if (showKeyboardDismiss && onDismissKeyboard != null) ...[
              Container(
                width: AppSpacing.borderWidth,
                height: 24,
                color: colorScheme.outlineVariant,
              ),
              const SizedBox(width: AppSpacing.gutterXs),
              AppIconButton(
                icon: Icons.keyboard_hide_rounded,
                tooltip: AppStrings.dismissKeyboard,
                iconColor: colorScheme.primary,
                onPressed: onDismissKeyboard,
              ),
              const SizedBox(width: AppSpacing.gutterSm),
            ],
          ],
        ),
      ),
    );
  }
}
