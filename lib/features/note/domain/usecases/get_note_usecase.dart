import 'package:injectable/injectable.dart';
import 'package:kilit_notum/core/services/lock_widget_sync_service.dart';
import 'package:kilit_notum/features/note/data/models/styled_segment_model.dart';
import 'package:kilit_notum/features/note/data/models/todo_item_model.dart';
import 'package:kilit_notum/features/note/domain/entities/note_entity.dart';
import 'package:kilit_notum/features/note/domain/repositories/note_repository.dart';

/// Kayıtlı notu yerel depolamadan getirir ve varsa widget üzerindeki
/// doğrudan checkbox değişikliklerini ana nota uygular.
@lazySingleton
class GetNoteUseCase {
  const GetNoteUseCase(
    this._repository,
    this._lockWidgetSyncService,
  );

  final NoteRepository _repository;
  final LockWidgetSyncService _lockWidgetSyncService;

  Future<NoteEntity> call() async {
    final stored = await _repository.getNote();
    final pending = await _lockWidgetSyncService
        .consumePendingWidgetNoteUpdate();
    if (pending == null) return stored;

    final rawSegments = pending['segments'];
    final parsedSegments = <StyledSegmentModel>[];
    if (rawSegments is List) {
      for (final item in rawSegments) {
        if (item is Map<String, dynamic>) {
          parsedSegments.add(StyledSegmentModel.fromJson(item));
        } else if (item is Map) {
          parsedSegments.add(
            StyledSegmentModel.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    final rawTodos = pending['todos'];
    final parsedTodos = <TodoItemModel>[];
    if (rawTodos is List) {
      for (final item in rawTodos) {
        if (item is Map<String, dynamic>) {
          parsedTodos.add(TodoItemModel.fromJson(item));
        } else if (item is Map) {
          parsedTodos.add(
            TodoItemModel.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    final merged = stored.copyWith(
      segments: rawSegments is List ? parsedSegments : stored.segments,
      todos: rawTodos is List ? parsedTodos : stored.todos,
    );
    await _repository.saveNote(merged);
    return merged;
  }
}
