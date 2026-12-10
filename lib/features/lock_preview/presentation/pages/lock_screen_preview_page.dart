import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kilit_notum/core/theme/app_spacing.dart';
import 'package:kilit_notum/features/lock_preview/presentation/widgets/lock_clock_header.dart';
import 'package:kilit_notum/features/lock_preview/presentation/widgets/lock_note_widget_card.dart';
import 'package:kilit_notum/features/lock_preview/presentation/widgets/lock_preview_footer.dart';
import 'package:kilit_notum/features/lock_preview/presentation/widgets/lock_wallpaper_backdrop.dart';
import 'package:kilit_notum/features/note/presentation/bloc/note_bloc.dart';
import 'package:kilit_notum/features/note/presentation/bloc/note_state.dart';
import 'package:kilit_notum/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:kilit_notum/features/settings/presentation/bloc/settings_event.dart';
import 'package:kilit_notum/features/settings/presentation/bloc/settings_state.dart';
import 'package:material_ui/material_ui.dart';

/// Tam ekran canlı kilit ekranı widget önizleme sayfası.
class LockScreenPreviewPage extends StatelessWidget {
  const LockScreenPreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const LockWallpaperBackdrop(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageMargin,
                vertical: AppSpacing.gutterLg,
              ),
              child: BlocBuilder<NoteBloc, NoteState>(
                builder: (context, noteState) {
                  return BlocBuilder<SettingsBloc, SettingsState>(
                    builder: (context, settingsState) {
                      final settings = settingsState.settings;
                      return Column(
                        children: [
                          LockClockHeader(
                            dateTime: now,
                            onBack: () {
                              if (GoRouter.maybeOf(context)?.canPop() == true) {
                                context.pop();
                              }
                            },
                          ),
                          Expanded(
                            child: Center(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.gutterLg,
                                ),
                                child: LockNoteWidgetCard(
                                  note: noteState.note,
                                  settings: settings,
                                  previewTime: now,
                                ),
                              ),
                            ),
                          ),
                          LockPreviewFooter(
                            isTransparent: settings.isTransparentBackground,
                            onToggleTransparency: () => context
                                .read<SettingsBloc>()
                                .add(const SettingsTransparencyToggled()),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
