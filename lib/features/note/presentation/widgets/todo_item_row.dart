import 'package:kilit_notum/core/constants/app_strings.dart';
import 'package:kilit_notum/core/theme/app_radii.dart';
import 'package:kilit_notum/core/theme/app_spacing.dart';
import 'package:kilit_notum/core/theme/app_theme_extension.dart';
import 'package:kilit_notum/core/widgets/app_icon_button.dart';
import 'package:kilit_notum/features/note/domain/entities/styled_segment_entity.dart';
import 'package:kilit_notum/features/note/domain/entities/todo_item_entity.dart';
import 'package:material_ui/material_ui.dart';

/// Tek bir yapılacaklar satırı: onay kutusu, düzenlenebilir metin ve silme düğmesi.
class TodoItemRow extends StatefulWidget {
  const TodoItemRow({
    super.key,
    required this.todo,
    required this.fontSize,
    required this.onToggled,
    required this.onTextChanged,
    required this.onDeleted,
  });

  final TodoItemEntity todo;
  final double fontSize;
  final VoidCallback onToggled;
  final ValueChanged<String> onTextChanged;
  final VoidCallback onDeleted;

  @override
  State<TodoItemRow> createState() => _TodoItemRowState();
}

class _TodoItemRowState extends State<TodoItemRow> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.todo.text);
  }

  @override
  void didUpdateWidget(covariant TodoItemRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.todo.text != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.todo.text,
        selection: TextSelection.collapsed(offset: widget.todo.text.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color? _resolveHighlight(BuildContext context) {
    final kilitTheme = context.kilitTheme;
    return switch (widget.todo.highlightColor) {
      NoteHighlightColor.none => null,
      NoteHighlightColor.amber => kilitTheme.highlightAmber,
      NoteHighlightColor.mint => kilitTheme.highlightMint,
      NoteHighlightColor.blush => kilitTheme.highlightBlush,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final highlightColor = _resolveHighlight(context);
    final isCompleted = widget.todo.isCompleted;

    final targetSize = widget.fontSize * 1.25;
    final scale = targetSize / 18.0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: targetSize + 6,
          height: targetSize + 6,
          child: Transform.scale(
            scale: scale,
            child: Checkbox(
              shape: const CircleBorder(),
              value: isCompleted,
              activeColor: colorScheme.secondary,
              onChanged: (_) => widget.onToggled(),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.gutterMd),
        Expanded(
          child: Container(
            padding: highlightColor != null
                ? const EdgeInsets.symmetric(
                    horizontal: AppSpacing.gutterXs,
                    vertical: 2,
                  )
                : EdgeInsets.zero,
            decoration: highlightColor != null
                ? BoxDecoration(
                    color: highlightColor,
                    borderRadius: AppRadii.borderSm,
                  )
                : null,
            child: TextField(
              controller: _controller,
              onChanged: widget.onTextChanged,
              maxLines: null,
              textCapitalization: TextCapitalization.sentences,
              style: context.textTheme.bodyLarge?.copyWith(
                fontSize: widget.fontSize,
                height: 1.45,
                color: isCompleted
                    ? colorScheme.onSurfaceVariant
                    : colorScheme.onSurface,
                decoration: isCompleted
                    ? TextDecoration.lineThrough
                    : TextDecoration.none,
              ),
              decoration: InputDecoration(
                hintText: AppStrings.newTodoPlaceholder,
                hintStyle: context.textTheme.bodyLarge?.copyWith(
                  fontSize: widget.fontSize,
                  color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.gutterXs),
        AppIconButton(
          icon: Icons.close_rounded,
          tooltip: AppStrings.clearNote,
          iconSize: 16,
          size: 28,
          iconColor: colorScheme.onSurfaceVariant,
          onPressed: widget.onDeleted,
        ),
      ],
    );
  }
}
