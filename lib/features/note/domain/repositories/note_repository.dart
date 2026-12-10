import 'package:kilit_notum/features/note/domain/entities/note_entity.dart';

/// Not verisi için repository sözleşmesi.
abstract interface class NoteRepository {
  Future<NoteEntity> getNote();
  Future<void> saveNote(NoteEntity note);
  Future<void> clearNote({double? preservedFontSize});
}
