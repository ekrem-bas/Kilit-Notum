import 'package:kilit_notum/core/constants/app_strings.dart';
import 'package:kilit_notum/core/theme/app_spacing.dart';
import 'package:kilit_notum/features/note/domain/entities/todo_item_entity.dart';
import 'package:kilit_notum/features/note/presentation/widgets/todo_item_row.dart';
import 'package:material_ui/material_ui.dart';

/// Editör gövdesinin altındaki ayrılmış yapılacaklar listesi bölümü.
class TodoListSection extends StatelessWidget {
  const TodoListSection({
    super.key,
    required this.todos,
    required this.fontSize,
    required this.onTodoToggled,
    required this.onTodoTextChanged,
    required this.onTodoDeleted,
  });

  final List<TodoItemEntity> todos;
  final double fontSize;
  final ValueChanged<String> onTodoToggled;
  final void Function(String todoId, String text) onTodoTextChanged;
  final ValueChanged<String> onTodoDeleted;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppStrings.todoListSemantics,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(),
          const SizedBox(height: AppSpacing.gutterMd),
          for (var i = 0; i < todos.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.gutterSm),
            TodoItemRow(
              key: ValueKey(todos[i].id),
              todo: todos[i],
              fontSize: fontSize,
              onToggled: () => onTodoToggled(todos[i].id),
              onTextChanged: (text) => onTodoTextChanged(todos[i].id, text),
              onDeleted: () => onTodoDeleted(todos[i].id),
            ),
          ],
        ],
      ),
    );
  }
}
