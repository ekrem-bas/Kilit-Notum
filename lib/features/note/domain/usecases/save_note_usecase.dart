import 'package:injectable/injectable.dart';
import 'package:kilit_notum/core/services/lock_widget_sync_service.dart';
import 'package:kilit_notum/features/note/domain/entities/note_entity.dart';
import 'package:kilit_notum/features/note/domain/repositories/note_repository.dart';

/// Notu kalıcı depoya kaydeder ve kilit ekranı widget'ını günceller.
@lazySingleton
class SaveNoteUseCase {
  const SaveNoteUseCase(
    this._repository,
    this._lockWidgetSyncService,
  );

  final NoteRepository _repository;
  final LockWidgetSyncService _lockWidgetSyncService;

  Future<void> call(NoteEntity note) async {
    await _repository.saveNote(note);
    await _lockWidgetSyncService.syncNotePayload(note.toSyncPayload());
  }
}
