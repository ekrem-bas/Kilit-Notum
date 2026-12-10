import 'package:injectable/injectable.dart';
import 'package:kilit_notum/features/note/data/datasources/note_local_datasource.dart';
import 'package:kilit_notum/features/note/data/models/note_model.dart';
import 'package:kilit_notum/features/note/domain/entities/note_entity.dart';
import 'package:kilit_notum/features/note/domain/repositories/note_repository.dart';

@LazySingleton(as: NoteRepository)
class NoteRepositoryImpl implements NoteRepository {
  const NoteRepositoryImpl(this._localDataSource);

  final NoteLocalDataSource _localDataSource;

  @override
  Future<NoteEntity> getNote() => _localDataSource.getNote();

  @override
  Future<void> saveNote(NoteEntity note) {
    return _localDataSource.saveNote(NoteModel.fromEntity(note));
  }

  @override
  Future<void> clearNote({double? preservedFontSize}) =>
      _localDataSource.clearNote(preservedFontSize: preservedFontSize);
}
