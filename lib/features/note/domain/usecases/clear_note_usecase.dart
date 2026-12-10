import 'package:injectable/injectable.dart';
import 'package:kilit_notum/core/services/lock_widget_sync_service.dart';
import 'package:kilit_notum/features/note/domain/entities/note_entity.dart';
import 'package:kilit_notum/features/note/domain/repositories/note_repository.dart';

/// Kayıtlı notu temizler ve kilit ekranı widget'ını sıfırlar.
@lazySingleton
class ClearNoteUseCase {
  const ClearNoteUseCase(
    this._repository,
    this._lockWidgetSyncService,
  );

  final NoteRepository _repository;
  final LockWidgetSyncService _lockWidgetSyncService;

  Future<void> call({double? preservedFontSize}) async {
    await _repository.clearNote(preservedFontSize: preservedFontSize);
    await _lockWidgetSyncService.syncNotePayload(
      NoteEntity.empty.toSyncPayload(),
    );
  }
}
