import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kilit_not/core/router/app_routes.dart';
import 'package:kilit_not/core/theme/app_spacing.dart';
import 'package:kilit_not/features/note/presentation/bloc/note_bloc.dart';
import 'package:kilit_not/features/note/presentation/bloc/note_state.dart';
import 'package:kilit_not/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:kilit_not/features/settings/presentation/bloc/settings_event.dart';
import 'package:kilit_not/features/settings/presentation/bloc/settings_state.dart';
import 'package:kilit_not/features/settings/presentation/widgets/appearance_settings_card.dart';
import 'package:kilit_not/features/settings/presentation/widgets/content_preferences_card.dart';
import 'package:kilit_not/features/settings/presentation/widgets/live_widget_preview_section.dart';
import 'package:kilit_not/features/settings/presentation/widgets/settings_app_bar.dart';
import 'package:kilit_not/features/settings/presentation/widgets/theme_mode_card.dart';
import 'package:material_ui/material_ui.dart';

/// Widget görünüm, içerik ve uygulama teması ayarları koordinatör sayfası.
class WidgetSettingsPage extends StatefulWidget {
  const WidgetSettingsPage({super.key});

  @override
  State<WidgetSettingsPage> createState() => _WidgetSettingsPageState();
}

class _WidgetSettingsPageState extends State<WidgetSettingsPage> {
  @override
  void initState() {
    super.initState();
    context.read<SettingsBloc>().add(const SettingsDraftReset());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SettingsBloc, SettingsState>(
      listenWhen: (previous, current) =>
          previous.status == SettingsStatus.saving &&
          current.status == SettingsStatus.saved,
      listener: (context, state) {
        if (GoRouter.maybeOf(context)?.canPop() == true) {
          context.pop();
        }
      },
      builder: (context, settingsState) {
        final settingsBloc = context.read<SettingsBloc>();
        final draft = settingsState.draftSettings;

        return Scaffold(
          body: Column(
            children: [
              SettingsAppBar(
                isSaving: settingsState.status == SettingsStatus.saving,
                onBack: () {
                  if (GoRouter.maybeOf(context)?.canPop() == true) {
                    context.pop();
                  }
                },
                onApply: () => settingsBloc.add(const SettingsApplied()),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.pageMargin,
                    vertical: AppSpacing.section,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BlocBuilder<NoteBloc, NoteState>(
                        builder: (context, noteState) {
                          return LiveWidgetPreviewSection(
                            note: noteState.note,
                            settings: draft,
                            onOpenFullPreview: () =>
                                context.push(AppRoutes.lockPreview),
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.section),
                      AppearanceSettingsCard(
                        settings: draft,
                        onTransparentChanged: (val) => settingsBloc
                            .add(SettingsTransparentChanged(val)),
                        onOpacityChanged: (val) =>
                            settingsBloc.add(SettingsOpacityChanged(val)),
                        onFrostedGlassChanged: (val) => settingsBloc
                            .add(SettingsFrostedGlassChanged(val)),
                      ),
                      const SizedBox(height: AppSpacing.section),
                      ContentPreferencesCard(
                        settings: draft,
                        onShowCompletedChanged: (val) => settingsBloc
                            .add(SettingsShowCompletedTodosChanged(val)),
                        onShowTimeBadgeChanged: (val) => settingsBloc
                            .add(SettingsShowTimeBadgeChanged(val)),
                      ),
                      const SizedBox(height: AppSpacing.section),
                      ThemeModeCard(
                        selectedTheme: settingsState.settings.themePreference,
                        onThemeChanged: (pref) => settingsBloc
                            .add(SettingsThemePreferenceChanged(pref)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
