import 'package:flutter_test/flutter_test.dart';
import 'package:kilit_notum/features/note/domain/entities/styled_segment_entity.dart';
import 'package:kilit_notum/features/note/presentation/controllers/rich_note_text_controller.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('RichNoteTextController', () {
    test(
      'loadFromSegments and toSegments round-trip and merge adjacent runs',
      () {
        final controller = RichNoteTextController();
        controller.loadFromSegments(const [
          StyledSegmentEntity(
            text: 'Merhaba ',
            style: SegmentStyle(isBold: true),
          ),
          StyledSegmentEntity(text: 'Dünya', style: SegmentStyle(isBold: true)),
          StyledSegmentEntity(text: '!', style: SegmentStyle.plain),
        ]);

        expect(controller.text, 'Merhaba Dünya!');
        expect(controller.toSegments(), const [
          StyledSegmentEntity(
            text: 'Merhaba Dünya',
            style: SegmentStyle(isBold: true),
          ),
          StyledSegmentEntity(text: '!', style: SegmentStyle.plain),
        ]);
      },
    );

    test('toggles bold/italic/underline/strikethrough on selected range', () {
      var changedCount = 0;
      final controller = RichNoteTextController(
        initialSegments: const [StyledSegmentEntity(text: 'Selam KilitNot')],
        onDocumentChanged: () => changedCount++,
      );

      controller.selection = const TextSelection(
        baseOffset: 0,
        extentOffset: 5,
      );
      controller.toggleBold();
      controller.toggleItalic();
      controller.toggleUnderline();
      controller.toggleStrikethrough();

      expect(changedCount, 4);
      expect(controller.toSegments(), const [
        StyledSegmentEntity(
          text: 'Selam',
          style: SegmentStyle(
            isBold: true,
            isItalic: true,
            isUnderline: true,
            isStrikethrough: true,
          ),
        ),
        StyledSegmentEntity(text: ' KilitNot'),
      ]);

      controller.toggleBold();
      expect(controller.toSegments().first.style.isBold, isFalse);
    });

    test('applies pending active style when typing at collapsed cursor', () {
      final controller = RichNoteTextController();
      controller.toggleBold();
      controller.setInkColor(NoteInkColor.terracotta);

      controller.value = const TextEditingValue(
        text: 'Not',
        selection: TextSelection.collapsed(offset: 3),
      );

      expect(controller.toSegments(), const [
        StyledSegmentEntity(
          text: 'Not',
          style: SegmentStyle(
            isBold: true,
            inkColor: NoteInkColor.terracotta,
          ),
        ),
      ]);
    });

    test(
      'toggles highlight color off when same highlight is selected again',
      () {
        final controller = RichNoteTextController(
          initialSegments: const [StyledSegmentEntity(text: 'Ekmek')],
        );
        controller.selection = const TextSelection(
          baseOffset: 0,
          extentOffset: 5,
        );

        controller.setHighlightColor(NoteHighlightColor.amber);
        expect(
          controller.toSegments().first.style.highlightColor,
          NoteHighlightColor.amber,
        );

        controller.setHighlightColor(NoteHighlightColor.amber);
        expect(
          controller.toSegments().first.style.highlightColor,
          NoteHighlightColor.none,
        );
      },
    );

    test('preserves surrounding styles when editing middle characters', () {
      final controller = RichNoteTextController(
        initialSegments: const [
          StyledSegmentEntity(text: 'AB', style: SegmentStyle(isBold: true)),
          StyledSegmentEntity(
            text: 'CD',
            style: SegmentStyle(inkColor: NoteInkColor.forest),
          ),
        ],
      );

      controller.value = const TextEditingValue(
        text: 'AXBCD',
        selection: TextSelection.collapsed(offset: 2),
      );

      expect(controller.toSegments(), const [
        StyledSegmentEntity(text: 'AXB', style: SegmentStyle(isBold: true)),
        StyledSegmentEntity(
          text: 'CD',
          style: SegmentStyle(inkColor: NoteInkColor.forest),
        ),
      ]);
    });

    test('clearFormatting resets styles on selection', () {
      final controller = RichNoteTextController(
        initialSegments: const [
          StyledSegmentEntity(
            text: 'Önemli',
            style: SegmentStyle(
              isBold: true,
              inkColor: NoteInkColor.ocean,
              highlightColor: NoteHighlightColor.mint,
            ),
          ),
        ],
      );
      controller.selection = const TextSelection(
        baseOffset: 0,
        extentOffset: 6,
      );
      controller.clearFormatting();

      expect(controller.toSegments(), const [
        StyledSegmentEntity(text: 'Önemli', style: SegmentStyle.plain),
      ]);
    });

    test('toggleBulletOnCurrentLine adds and removes bullet prefix', () {
      final controller = RichNoteTextController(
        initialSegments: const [StyledSegmentEntity(text: 'İlk satır\nİkinci')],
      );
      controller.selection = const TextSelection.collapsed(offset: 13);

      controller.toggleBulletOnCurrentLine();
      expect(controller.text, 'İlk satır\n• İkinci');

      controller.toggleBulletOnCurrentLine();
      expect(controller.text, 'İlk satır\nİkinci');
    });

    test(
      'toggleCheckboxOnCurrentLine inserts at cursor line and toggles off',
      () {
        final controller = RichNoteTextController(
          initialSegments: const [
            StyledSegmentEntity(text: 'İlk satır\nİkinci satır\nÜçüncü'),
          ],
        );
        controller.selection = const TextSelection.collapsed(offset: 13);

        controller.toggleCheckboxOnCurrentLine();
        expect(controller.text, 'İlk satır\n☐ İkinci satır\nÜçüncü');
        expect(controller.selection.baseOffset, 15);

        controller.toggleCheckboxOnCurrentLine();
        expect(controller.text, 'İlk satır\nİkinci satır\nÜçüncü');
      },
    );

    test(
      'pressing Enter on non-empty checkbox line inserts new checkbox below',
      () {
        final controller = RichNoteTextController(
          initialSegments: const [StyledSegmentEntity(text: '☐ Ekmek al')],
        );
        controller.selection = const TextSelection.collapsed(offset: 10);

        controller.value = const TextEditingValue(
          text: '☐ Ekmek al\n',
          selection: TextSelection.collapsed(offset: 11),
        );

        expect(controller.text, '☐ Ekmek al\n☐ ');
        expect(controller.selection.baseOffset, 13);
      },
    );

    test('pressing Enter on empty checkbox line removes checkbox cleanly', () {
      final controller = RichNoteTextController(
        initialSegments: const [StyledSegmentEntity(text: '☐ Ekmek al\n☐ ')],
      );
      controller.selection = const TextSelection.collapsed(offset: 13);

      controller.value = const TextEditingValue(
        text: '☐ Ekmek al\n☐ \n',
        selection: TextSelection.collapsed(offset: 14),
      );

      expect(controller.text, '☐ Ekmek al\n');
      expect(controller.selection.baseOffset, 11);
    });

    test(
      'toggleCheckboxCheckedAtCursorTap toggles checkbox only on box tap',
      () {
        final controller = RichNoteTextController(
          initialSegments: const [StyledSegmentEntity(text: '☐ Ekmek al')],
        );

        controller.selection = const TextSelection.collapsed(offset: 5);
        expect(controller.toggleCheckboxCheckedAtCursorTap(), isFalse);
        expect(controller.text, '☐ Ekmek al');

        controller.selection = const TextSelection.collapsed(offset: 1);
        expect(controller.toggleCheckboxCheckedAtCursorTap(), isTrue);
        expect(controller.text, '☑ Ekmek al');

        controller.selection = const TextSelection.collapsed(offset: 0);
        expect(controller.toggleCheckboxCheckedAtCursorTap(), isTrue);
        expect(controller.text, '☐ Ekmek al');
      },
    );

    test('typing "- " at line start converts to bullet point', () {
      final controller = RichNoteTextController(
        initialSegments: const [StyledSegmentEntity(text: '-')],
      );

      controller.value = const TextEditingValue(
        text: '- ',
        selection: TextSelection.collapsed(offset: 2),
      );

      expect(controller.text, '• ');
      expect(controller.selection.baseOffset, 2);

      controller.value = const TextEditingValue(
        text: '• İlk\n-',
        selection: TextSelection.collapsed(offset: 7),
      );
      controller.value = const TextEditingValue(
        text: '• İlk\n- ',
        selection: TextSelection.collapsed(offset: 8),
      );

      expect(controller.text, '• İlk\n• ');
      expect(controller.selection.baseOffset, 8);
    });

    test('typing "- " mid-sentence does not convert to bullet point', () {
      final controller = RichNoteTextController(
        initialSegments: const [StyledSegmentEntity(text: 'abc-')],
      );

      controller.value = const TextEditingValue(
        text: 'abc- ',
        selection: TextSelection.collapsed(offset: 5),
      );

      expect(controller.text, 'abc- ');
    });

    test(
      'pressing Enter on non-empty bullet line inserts new bullet below',
      () {
        final controller = RichNoteTextController(
          initialSegments: const [StyledSegmentEntity(text: '• Elma')],
        );

        controller.value = const TextEditingValue(
          text: '• Elma\n',
          selection: TextSelection.collapsed(offset: 7),
        );

        expect(controller.text, '• Elma\n• ');
        expect(controller.selection.baseOffset, 9);
      },
    );

    test('pressing Enter on empty bullet line removes bullet cleanly', () {
      final controller = RichNoteTextController(
        initialSegments: const [StyledSegmentEntity(text: '• Elma\n• ')],
      );

      controller.value = const TextEditingValue(
        text: '• Elma\n• \n',
        selection: TextSelection.collapsed(offset: 10),
      );

      expect(controller.text, '• Elma\n');
      expect(controller.selection.baseOffset, 7);
    });

    test(
      'pressing Enter on middle checkbox or bullet line before trailing lines inserts prefix below',
      () {
        final checkboxController = RichNoteTextController(
          initialSegments: const [
            StyledSegmentEntity(text: '1. satır\n☐ 2. satır\n3. satır'),
          ],
        );

        // "1. satır\n☐ 2. satır" sonu = indeks 19 (hemen ardından "\n3. satır" geliyor).
        checkboxController.value = const TextEditingValue(
          text: '1. satır\n☐ 2. satır\n\n3. satır',
          selection: TextSelection.collapsed(offset: 20),
        );

        expect(
          checkboxController.text,
          '1. satır\n☐ 2. satır\n☐ \n3. satır',
        );
        expect(checkboxController.selection.baseOffset, 22);

        final bulletController = RichNoteTextController(
          initialSegments: const [
            StyledSegmentEntity(text: '1. satır\n• 2. satır\n3. satır'),
          ],
        );

        bulletController.value = const TextEditingValue(
          text: '1. satır\n• 2. satır\n\n3. satır',
          selection: TextSelection.collapsed(offset: 20),
        );

        expect(
          bulletController.text,
          '1. satır\n• 2. satır\n• \n3. satır',
        );
        expect(bulletController.selection.baseOffset, 22);
      },
    );

    test(
      'isCurrentLineCheckbox and isCurrentLineBullet track cursor line mode',
      () {
        final controller = RichNoteTextController(
          initialSegments: const [
            StyledSegmentEntity(text: 'Normal satır\n☐ Görev\n• Madde'),
          ],
        );

        controller.selection = const TextSelection.collapsed(offset: 3);
        expect(controller.isCurrentLineCheckbox, isFalse);
        expect(controller.isCurrentLineBullet, isFalse);

        controller.selection = const TextSelection.collapsed(offset: 16);
        expect(controller.isCurrentLineCheckbox, isTrue);
        expect(controller.isCurrentLineBullet, isFalse);

        controller.selection = const TextSelection.collapsed(offset: 24);
        expect(controller.isCurrentLineCheckbox, isFalse);
        expect(controller.isCurrentLineBullet, isTrue);
      },
    );

    testWidgets(
      'buildTextSpan renders round Material glyphs scaled at 1.25x with 1:1 text length',
      (tester) async {
        final controller = RichNoteTextController(
          initialSegments: const [
            StyledSegmentEntity(text: '☐ Alınacak\n☑ Alındı'),
          ],
        );

        late TextSpan builtSpan;
        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) {
                builtSpan = controller.buildTextSpan(
                  context: context,
                  style: const TextStyle(fontSize: 16),
                  withComposing: false,
                );
                return const SizedBox.shrink();
              },
            ),
          ),
        );

        expect(builtSpan.toPlainText().length, controller.text.length);
        final children = builtSpan.children!.cast<TextSpan>();
        final uncheckedSpan = children[0];
        final checkedSpan = children[2];

        expect(
          uncheckedSpan.text,
          String.fromCharCode(Icons.radio_button_unchecked.codePoint),
        );
        expect(
          uncheckedSpan.style?.fontFamily,
          Icons.radio_button_unchecked.fontFamily,
        );
        expect(uncheckedSpan.style?.fontSize, 16 * 1.25);
        expect(uncheckedSpan.style?.color, Colors.transparent);
        expect(
          uncheckedSpan.style?.shadows?.single.offset,
          const Offset(
            0,
            16 * RichNoteTextController.checkboxBaselineOffsetFactor,
          ),
        );

        expect(
          checkedSpan.text,
          String.fromCharCode(Icons.check_circle.codePoint),
        );
        expect(checkedSpan.style?.fontFamily, Icons.check_circle.fontFamily);
        expect(checkedSpan.style?.fontSize, 16 * 1.25);
        expect(checkedSpan.style?.color, Colors.transparent);
        expect(
          checkedSpan.style?.shadows?.single.offset,
          const Offset(
            0,
            16 * RichNoteTextController.checkboxBaselineOffsetFactor,
          ),
        );
      },
    );

    test('increaseFontSize and decreaseFontSize affect only selection or subsequent typing', () {
      final controller = RichNoteTextController(
        initialSegments: const [StyledSegmentEntity(text: 'Merhaba Dünya')],
      );

      controller.selection = const TextSelection(
        baseOffset: 8,
        extentOffset: 13,
      );
      controller.increaseFontSize(16.0);

      final segments = controller.toSegments();
      expect(segments, hasLength(2));
      expect(segments[0].text, 'Merhaba ');
      expect(segments[0].style.fontSize, isNull);
      expect(segments[1].text, 'Dünya');
      expect(segments[1].style.fontSize, 18.0);

      controller.selection = const TextSelection.collapsed(offset: 13);
      controller.increaseFontSize(16.0);
      controller.value = const TextEditingValue(
        text: 'Merhaba Dünya!',
        selection: TextSelection.collapsed(offset: 14),
      );
      final updated = controller.toSegments();
      expect(updated.last.text, '!');
      expect(updated.last.style.fontSize, 20.0);
    });
  });
}
