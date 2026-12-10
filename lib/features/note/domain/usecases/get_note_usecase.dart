import 'package:injectable/injectable.dart';
import 'package:kilit_not/features/note/domain/entities/note_entity.dart';
import 'package:kilit_not/features/note/domain/repositories/note_repository.dart';

/// Kayıtlı notu yerel depolamadan getirir.
@lazySingleton
class GetNoteUseCase {
  const GetNoteUseCase(this._repository);

  final NoteRepository _repository;

  Future<NoteEntity> call() => _repository.getNote();
}
