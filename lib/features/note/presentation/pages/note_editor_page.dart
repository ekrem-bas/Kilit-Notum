import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kilit_notum/core/router/app_routes.dart';
import 'package:kilit_notum/core/theme/app_spacing.dart';
import 'package:kilit_notum/features/note/domain/entities/note_entity.dart';
import 'package:kilit_notum/features/note/presentation/bloc/note_bloc.dart';
import 'package:kilit_notum/features/note/presentation/bloc/note_event.dart';
import 'package:kilit_notum/features/note/presentation/bloc/note_state.dart';
import 'package:kilit_notum/features/note/presentation/controllers/rich_note_text_controller.dart';
import 'package:kilit_notum/features/note/presentation/widgets/formatting_toolbar.dart';
import 'package:kilit_notum/features/note/presentation/widgets/note_app_bar.dart';
import 'package:kilit_notum/features/note/presentation/widgets/note_editor_body.dart';
import 'package:kilit_notum/features/note/presentation/widgets/note_meta_row.dart';
import 'package:kilit_notum/features/note/presentation/widgets/save_feedback_toast.dart';
import 'package:material_ui/material_ui.dart';

/// Tek sayfalık kilit ekranı not editörü koordinatör sayfası.
class NoteEditorPage extends StatefulWidget {
  const NoteEditorPage({super.key});

  @override
  State<NoteEditorPage> createState() => _NoteEditorPageState();
}

class _NoteEditorPageState extends State<NoteEditorPage>
    with WidgetsBindingObserver {
  late final TextEditingController _titleController;
  late final RichNoteTextController _bodyController;
  late final FocusNode _bodyFocusNode;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final initialNote = context.read<NoteBloc>().state.note;
    _titleController = TextEditingController(text: initialNote.title);
    _bodyController = RichNoteTextController(
      initialSegments: initialNote.segments,
      onDocumentChanged: _onBodyDocumentChanged,
    );
    _bodyFocusNode = FocusNode();
  }

  void _handleInsertInlineCheckbox() {
    _bodyController.toggleCheckboxOnCurrentLine();
    _bodyFocusNode.requestFocus();
  }

  void _onBodyDocumentChanged() {
    if (!mounted) return;
    context.read<NoteBloc>().add(
      NoteBodySegmentsChanged(_bodyController.toSegments()),
    );
  }

  void _syncControllersFromNote(NoteEntity note) {
    if (_titleController.text != note.title) {
      _titleController.text = note.title;
    }
    if (_bodyController.text != note.plainBody ||
        !listEquals(_bodyController.toSegments(), note.segments)) {
      _bodyController.loadFromSegments(note.segments);
    }
  }

  Future<void> _pickReminderTime(
    BuildContext context,
    String? currentReminder,
  ) async {
    final initialTime = _parseTimeOfDay(currentReminder) ?? TimeOfDay.now();
    final picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );
    if (picked == null || !context.mounted) return;

    final formatted =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    context.read<NoteBloc>().add(NoteReminderTimeChanged(formatted));
  }

  TimeOfDay? _parseTimeOfDay(String? raw) {
    if (raw == null || !raw.contains(':')) return null;
    final parts = raw.split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  @override
  void didChangeMetrics() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      final noteBloc = context.read<NoteBloc>();
      if (!noteBloc.state.hasUnsavedChanges) {
        noteBloc.add(const NoteLoaded());
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _titleController.dispose();
    _bodyController.dispose();
    _bodyFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NoteBloc, NoteState>(
      listenWhen: (previous, current) {
        final justLoaded =
            previous.status == NoteStatus.loading &&
            current.status == NoteStatus.loaded;
        final wasCleared =
            previous.note != current.note &&
            current.note.isEmpty &&
            (_titleController.text.isNotEmpty ||
                _bodyController.text.isNotEmpty);
        final syncedFromWidget =
            previous.savedNote != current.savedNote &&
            !current.hasUnsavedChanges;
        return justLoaded || wasCleared || syncedFromWidget;
      },
      listener: (context, state) {
        _syncControllersFromNote(state.note);
      },
      builder: (context, state) {
        final noteBloc = context.read<NoteBloc>();
        final note = state.note;

        return Scaffold(
          body: Column(
            children: [
              NoteAppBar(
                statusLabel: state.statusLabel,
                canSave: state.canSave,
                isSaved: state.isSaved,
                onSave: () => noteBloc.add(const NoteSaved()),
                onOpenLockPreview: () => context.push(AppRoutes.lockPreview),
                onOpenSettings: () => context.push(AppRoutes.widgetSettings),
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
                  child: Stack(
                    children: [
                      SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.pageMargin,
                          AppSpacing.section,
                          AppSpacing.pageMargin,
                          AppSpacing.section,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ListenableBuilder(
                              listenable: _bodyController,
                              builder: (context, _) {
                                return NoteMetaRow(
                                  date: note.updatedAt ?? DateTime.now(),
                                  fontSize:
                                      _bodyController.activeStyle.fontSize ??
                                      note.fontSize,
                                  reminderTime: note.reminderTime,
                                  canClear:
                                      !state.isEmptyNote ||
                                      !state.savedNote.isEmpty,
                                  onPickReminderTime: () => _pickReminderTime(
                                    context,
                                    note.reminderTime,
                                  ),
                                  onClearReminderTime: () => noteBloc.add(
                                    const NoteReminderTimeChanged(null),
                                  ),
                                  onClearNote: () => noteBloc.add(
                                    NoteCleared(
                                      preservedFontSize:
                                          _bodyController
                                              .activeStyle
                                              .fontSize ??
                                          note.fontSize,
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: AppSpacing.gutterLg),
                            NoteEditorBody(
                              titleController: _titleController,
                              bodyController: _bodyController,
                              bodyFocusNode: _bodyFocusNode,
                              fontSize: note.fontSize,
                              alignment: note.alignment,
                              todos: note.todos,
                              isEmptyNote:
                                  state.isEmptyNote &&
                                  state.status != NoteStatus.initial &&
                                  state.status != NoteStatus.loading,
                              onTitleChanged: (value) =>
                                  noteBloc.add(NoteTitleChanged(value)),
                              onBodyTap: _bodyController
                                  .toggleCheckboxCheckedAtCursorTap,
                              onStartWithTodo: _handleInsertInlineCheckbox,
                              onTodoToggled: (id) =>
                                  noteBloc.add(NoteTodoToggled(id)),
                              onTodoTextChanged: (id, text) => noteBloc.add(
                                NoteTodoTextChanged(todoId: id, text: text),
                              ),
                              onTodoDeleted: (id) =>
                                  noteBloc.add(NoteTodoDeleted(id)),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        left: AppSpacing.pageMargin,
                        right: AppSpacing.pageMargin,
                        bottom: AppSpacing.gutterLg,
                        child: Center(
                          child: SaveFeedbackToast(
                            visible: state.showSaveFeedback,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ListenableBuilder(
                listenable: _bodyController,
                builder: (context, _) {
                  final activeFontSize =
                      _bodyController.activeStyle.fontSize ?? note.fontSize;
                  return FormattingToolbar(
                    fontSize: activeFontSize,
                    activeStyle: _bodyController.activeStyle,
                    alignment: note.alignment,
                    isCheckboxActive: _bodyController.isCurrentLineCheckbox,
                    isBulletActive: _bodyController.isCurrentLineBullet,
                    onDecreaseFont: () {
                      _bodyController.decreaseFontSize(note.fontSize);
                      if (_bodyController.text.isEmpty) {
                        noteBloc.add(const NoteFontSizeDecreased());
                      }
                    },
                    onIncreaseFont: () {
                      _bodyController.increaseFontSize(note.fontSize);
                      if (_bodyController.text.isEmpty) {
                        noteBloc.add(const NoteFontSizeIncreased());
                      }
                    },
                    onToggleBold: _bodyController.toggleBold,
                    onToggleItalic: _bodyController.toggleItalic,
                    onToggleUnderline: _bodyController.toggleUnderline,
                    onToggleStrikethrough: _bodyController.toggleStrikethrough,
                    onAddTodo: _handleInsertInlineCheckbox,
                    onToggleBullet: _bodyController.toggleBulletOnCurrentLine,
                    onSelectInk: _bodyController.setInkColor,
                    onSelectHighlight: _bodyController.setHighlightColor,
                    onAlignmentChanged: (alignment) =>
                        noteBloc.add(NoteAlignmentChanged(alignment)),
                    onClearFormatting: _bodyController.clearFormatting,
                    showKeyboardDismiss: View.of(context).viewInsets.bottom > 0,
                    onDismissKeyboard: () =>
                        FocusManager.instance.primaryFocus?.unfocus(),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
