import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:kilit_not/core/constants/storage_keys.dart';
import 'package:kilit_not/features/note/data/models/note_model.dart';
import 'package:kilit_not/features/note/domain/entities/note_entity.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Yerel depolama üzerinden not verisini okur, yazar ve temizler.
abstract interface class NoteLocalDataSource {
  Future<NoteModel> getNote();
  Future<void> saveNote(NoteModel model);
  Future<void> clearNote();
}

@LazySingleton(as: NoteLocalDataSource)
class NoteLocalDataSourceImpl implements NoteLocalDataSource {
  const NoteLocalDataSourceImpl(this._preferences);

  final SharedPreferences _preferences;

  @override
  Future<NoteModel> getNote() async {
    final raw = _preferences.getString(StorageKeys.noteData);
    if (raw == null || raw.isEmpty) {
      return NoteModel.fromEntity(NoteEntity.empty);
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return NoteModel.fromJson(decoded);
      }
      if (decoded is Map) {
        return NoteModel.fromJson(Map<String, dynamic>.from(decoded));
      }
    } on FormatException {
      return NoteModel.fromEntity(NoteEntity.empty);
    } on TypeError {
      return NoteModel.fromEntity(NoteEntity.empty);
    }

    return NoteModel.fromEntity(NoteEntity.empty);
  }

  @override
  Future<void> saveNote(NoteModel model) async {
    await _preferences.setString(
      StorageKeys.noteData,
      jsonEncode(model.toJson()),
    );
  }

  @override
  Future<void> clearNote() async {
    await _preferences.remove(StorageKeys.noteData);
  }
}
