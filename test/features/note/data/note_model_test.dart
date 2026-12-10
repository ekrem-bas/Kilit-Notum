import 'package:flutter_test/flutter_test.dart';
import 'package:kilit_notum/core/constants/editor_constants.dart';
import 'package:kilit_notum/features/note/data/models/note_model.dart';
import 'package:kilit_notum/features/note/data/models/styled_segment_model.dart';
import 'package:kilit_notum/features/note/data/models/todo_item_model.dart';
import 'package:kilit_notum/features/note/domain/entities/note_entity.dart';
import 'package:kilit_notum/features/note/domain/entities/note_text_alignment.dart';
import 'package:kilit_notum/features/note/domain/entities/styled_segment_entity.dart';

void main() {
  group('NoteModel', () {
    test('serializes and deserializes full note payload accurately', () {
      final updatedAt = DateTime(2026, 12, 10, 19, 30);
      final model = NoteModel(
        title: 'Akşam Planı',
        segments: const [
          StyledSegmentModel(text: 'Saat '),
          StyledSegmentModel(
            text: '19:30',
            style: SegmentStyle(
              isBold: true,
              inkColor: NoteInkColor.terracotta,
            ),
          ),
          StyledSegmentModel(
            text: ' unutma',
            style: SegmentStyle(
              isUnderline: true,
              highlightColor: NoteHighlightColor.amber,
            ),
          ),
        ],
        todos: const [
          TodoItemModel(
            id: '1',
            text: 'Ekmek al',
            isCompleted: false,
            highlightColor: NoteHighlightColor.amber,
          ),
          TodoItemModel(
            id: '2',
            text: 'Fatura öde',
            isCompleted: true,
          ),
        ],
        fontSize: 19,
        alignment: NoteTextAlignment.center,
        reminderTime: '19:30',
        updatedAt: updatedAt,
      );

      final decoded = NoteModel.fromJson(model.toJson());
      expect(decoded, model);
      expect(decoded.displayTimeBadge, '19:30');
    });

    test('clamps fontSize to EditorConstants bounds', () {
      final tooSmall = NoteModel.fromJson(const {'fontSize': 8});
      final tooLarge = NoteModel.fromJson(const {'fontSize': 40});

      expect(tooSmall.fontSize, EditorConstants.minFontSize);
      expect(tooLarge.fontSize, EditorConstants.maxFontSize);
    });

    test('falls back to NoteEntity.empty for empty json', () {
      final decoded = NoteModel.fromJson(const {});
      expect(decoded, NoteModel.fromEntity(NoteEntity.empty));
    });
  });
}
