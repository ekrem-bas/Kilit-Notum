import 'package:kilit_notum/core/constants/app_strings.dart';
import 'package:kilit_notum/core/theme/app_radii.dart';
import 'package:kilit_notum/core/theme/app_spacing.dart';
import 'package:kilit_notum/core/theme/app_theme_extension.dart';
import 'package:kilit_notum/features/lock_preview/presentation/widgets/lock_note_widget_card.dart';
import 'package:kilit_notum/features/lock_preview/presentation/widgets/lock_wallpaper_backdrop.dart';
import 'package:kilit_notum/features/note/domain/entities/note_entity.dart';
import 'package:kilit_notum/features/settings/domain/entities/widget_settings_entity.dart';
import 'package:material_ui/material_ui.dart';

/// Ayarlar sayfasının üstündeki canlı kilit ekranı widget önizleme kartı.
/// Dokunulduğunda tam ekran önizleme sayfasını açar.
class LiveWidgetPreviewSection extends StatelessWidget {
  const LiveWidgetPreviewSection({
    super.key,
    required this.note,
    required this.settings,
    required this.onOpenFullPreview,
  });

  final NoteEntity note;
  final WidgetSettingsEntity settings;
  final VoidCallback onOpenFullPreview;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppStrings.livePreviewLabel,
          style: context.textTheme.labelSmall,
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        Container(
          decoration: BoxDecoration(
            borderRadius: AppRadii.borderXl,
            color: context.colorScheme.inverseSurface,
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: AppRadii.borderXl,
            border: Border.all(
              color: context.colorScheme.outlineVariant,
              width: AppSpacing.borderWidth,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onOpenFullPreview,
              borderRadius: AppRadii.borderXl,
              child: Stack(
                children: [
                  const Positioned.fill(child: LockWallpaperBackdrop()),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.gutterLg),
                    child: LockNoteWidgetCard(
                      note: note,
                      settings: settings,
                      compact: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
