import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:kilit_notum/core/constants/editor_constants.dart';
import 'package:kilit_notum/core/constants/storage_keys.dart';
import 'package:kilit_notum/features/note/data/models/note_model.dart';
import 'package:kilit_notum/features/note/domain/entities/note_entity.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Yerel depolama üzerinden not verisini okur, yazar ve temizler.
abstract interface class NoteLocalDataSource {
  Future<NoteModel> getNote();
  Future<void> saveNote(NoteModel model);
  Future<void> clearNote({double? preservedFontSize});
}

@LazySingleton(as: NoteLocalDataSource)
class NoteLocalDataSourceImpl implements NoteLocalDataSource {
  const NoteLocalDataSourceImpl(this._preferences);

  final SharedPreferences _preferences;

  @override
  Future<NoteModel> getNote() async {
    final preferredFontSize =
        _preferences
            .getDouble(StorageKeys.preferredFontSize)
            ?.clamp(EditorConstants.minFontSize, EditorConstants.maxFontSize)
            .toDouble() ??
        EditorConstants.defaultFontSize;

    final raw = _preferences.getString(StorageKeys.noteData);
    if (raw == null || raw.isEmpty) {
      return NoteModel.fromEntity(NoteEntity(fontSize: preferredFontSize));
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
      return NoteModel.fromEntity(NoteEntity(fontSize: preferredFontSize));
    } on TypeError {
      return NoteModel.fromEntity(NoteEntity(fontSize: preferredFontSize));
    }

    return NoteModel.fromEntity(NoteEntity(fontSize: preferredFontSize));
  }

  @override
  Future<void> saveNote(NoteModel model) async {
    await _preferences.setDouble(
      StorageKeys.preferredFontSize,
      model.fontSize,
    );
    await _preferences.setString(
      StorageKeys.noteData,
      jsonEncode(model.toJson()),
    );
  }

  @override
  Future<void> clearNote({double? preservedFontSize}) async {
    if (preservedFontSize != null) {
      await _preferences.setDouble(
        StorageKeys.preferredFontSize,
        preservedFontSize
            .clamp(EditorConstants.minFontSize, EditorConstants.maxFontSize)
            .toDouble(),
      );
    }
    await _preferences.remove(StorageKeys.noteData);
  }
}
