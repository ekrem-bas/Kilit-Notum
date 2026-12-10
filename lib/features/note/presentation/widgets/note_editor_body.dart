import 'package:kilit_notum/core/constants/app_strings.dart';
import 'package:kilit_notum/core/theme/app_spacing.dart';
import 'package:kilit_notum/core/theme/app_theme_extension.dart';
import 'package:kilit_notum/features/note/domain/entities/note_text_alignment.dart';
import 'package:kilit_notum/features/note/domain/entities/todo_item_entity.dart';
import 'package:kilit_notum/features/note/presentation/controllers/rich_note_text_controller.dart';
import 'package:kilit_notum/features/note/presentation/widgets/note_empty_state_view.dart';
import 'package:kilit_notum/features/note/presentation/widgets/todo_list_section.dart';
import 'package:material_ui/material_ui.dart';

/// Başlık alanı, zengin metin editörü, yapılacaklar listesi ve boş durum kartını birleştirir.
class NoteEditorBody extends StatelessWidget {
  const NoteEditorBody({
    super.key,
    required this.titleController,
    required this.bodyController,
    required this.bodyFocusNode,
    required this.fontSize,
    required this.alignment,
    required this.todos,
    required this.isEmptyNote,
    required this.onTitleChanged,
    required this.onBodyTap,
    required this.onStartWithTodo,
    required this.onTodoToggled,
    required this.onTodoTextChanged,
    required this.onTodoDeleted,
  });

  final TextEditingController titleController;
  final RichNoteTextController bodyController;
  final FocusNode bodyFocusNode;
  final double fontSize;
  final NoteTextAlignment alignment;
  final List<TodoItemEntity> todos;
  final bool isEmptyNote;
  final ValueChanged<String> onTitleChanged;
  final VoidCallback onBodyTap;
  final VoidCallback onStartWithTodo;
  final ValueChanged<String> onTodoToggled;
  final void Function(String todoId, String text) onTodoTextChanged;
  final ValueChanged<String> onTodoDeleted;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    final textAlign = alignment == NoteTextAlignment.center
        ? TextAlign.center
        : TextAlign.start;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: titleController,
          onChanged: onTitleChanged,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          maxLines: 1,
          onSubmitted: (_) => bodyFocusNode.requestFocus(),
          style: textTheme.headlineLarge,
          decoration: InputDecoration(
            hintText: AppStrings.titleHint,
            hintStyle: textTheme.headlineLarge?.copyWith(
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.75),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.gutterMd),
        TextField(
          controller: bodyController,
          focusNode: bodyFocusNode,
          onTap: onBodyTap,
          textAlign: textAlign,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          maxLines: null,
          style: textTheme.bodyLarge?.copyWith(
            fontSize: fontSize,
            height: 1.53,
          ),
          decoration: InputDecoration(
            hintText: AppStrings.bodyHint,
            hintStyle: textTheme.bodyLarge?.copyWith(
              fontSize: fontSize,
              height: 1.53,
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.75),
            ),
          ),
        ),
        if (todos.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.gutterLg),
          TodoListSection(
            todos: todos,
            fontSize: fontSize,
            onTodoToggled: onTodoToggled,
            onTodoTextChanged: onTodoTextChanged,
            onTodoDeleted: onTodoDeleted,
          ),
        ],
        if (isEmptyNote) ...[
          const SizedBox(height: AppSpacing.section),
          NoteEmptyStateView(onStartWithTodo: onStartWithTodo),
        ],
      ],
    );
  }
}
