import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kilit_notum/core/constants/app_strings.dart';
import 'package:kilit_notum/core/di/injection.dart';
import 'package:kilit_notum/core/router/app_router.dart';
import 'package:kilit_notum/core/theme/app_theme.dart';
import 'package:kilit_notum/features/note/presentation/bloc/note_bloc.dart';
import 'package:kilit_notum/features/note/presentation/bloc/note_event.dart';
import 'package:kilit_notum/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:kilit_notum/features/settings/presentation/bloc/settings_event.dart';
import 'package:kilit_notum/features/settings/presentation/bloc/settings_state.dart';
import 'package:material_ui/material_ui.dart';

/// Uygulamanın kök widget'ı; merkezi tema ve BLoC sağlayıcılarını yönetir.
class KilitNotApp extends StatelessWidget {
  const KilitNotApp({
    super.key,
    this.settingsBloc,
    this.noteBloc,
    this.router,
  });

  final SettingsBloc? settingsBloc;
  final NoteBloc? noteBloc;
  final GoRouter? router;

  @override
  Widget build(BuildContext context) {
    final appRouter = router ?? getIt<AppRouter>().router;

    return MultiBlocProvider(
      providers: [
        if (settingsBloc != null)
          BlocProvider<SettingsBloc>.value(value: settingsBloc!)
        else
          BlocProvider<SettingsBloc>(
            lazy: false,
            create: (_) => getIt<SettingsBloc>()..add(const SettingsLoaded()),
          ),
        if (noteBloc != null)
          BlocProvider<NoteBloc>.value(value: noteBloc!)
        else
          BlocProvider<NoteBloc>(
            lazy: false,
            create: (_) => getIt<NoteBloc>()..add(const NoteLoaded()),
          ),
      ],
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          return MaterialApp.router(
            title: AppStrings.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: state.themeMode,
            routerConfig: appRouter,
          );
        },
      ),
    );
  }
}
