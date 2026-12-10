import 'dart:ui';

import 'package:kilit_not/core/constants/app_strings.dart';
import 'package:kilit_not/core/theme/app_motion.dart';
import 'package:kilit_not/core/theme/app_radii.dart';
import 'package:kilit_not/core/theme/app_spacing.dart';
import 'package:kilit_not/core/theme/app_theme_extension.dart';
import 'package:kilit_not/core/utils/turkish_date_formatter.dart';
import 'package:kilit_not/features/lock_preview/presentation/widgets/lock_styled_note_text.dart';
import 'package:kilit_not/features/note/domain/entities/note_entity.dart';
import 'package:kilit_not/features/settings/domain/entities/widget_settings_entity.dart';
import 'package:material_ui/material_ui.dart';

/// Ayarlar ve Tam Ekran Kilit Önizlemesinde paylaşılan canlı widget kartı.
class LockNoteWidgetCard extends StatelessWidget {
  const LockNoteWidgetCard({
    super.key,
    required this.note,
    required this.settings,
    this.compact = false,
    this.previewTime,
  });

  final NoteEntity note;
  final WidgetSettingsEntity settings;
  final bool compact;
  final DateTime? previewTime;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isTransparent = settings.isTransparentBackground;

    final Color backgroundColor;
    final Color borderColor;
    final Color foregroundColor;
    final Color mutedColor;
    final Color badgeIconColor;

    if (isTransparent) {
      backgroundColor = isDark
          ? colorScheme.surfaceContainerLow.withValues(
              alpha: settings.backgroundOpacity,
            )
          : colorScheme.inverseSurface.withValues(
              alpha: settings.backgroundOpacity,
            );
      borderColor = isDark
          ? colorScheme.outlineVariant
          : colorScheme.onPrimary.withValues(alpha: 0.25);
      foregroundColor = isDark ? colorScheme.onSurface : colorScheme.onPrimary;
      mutedColor = isDark
          ? colorScheme.onSurfaceVariant
          : colorScheme.onPrimary.withValues(alpha: 0.8);
      badgeIconColor = isDark
          ? colorScheme.primary
          : colorScheme.onPrimary.withValues(alpha: 0.9);
    } else {
      backgroundColor = colorScheme.surfaceContainerLow;
      borderColor = colorScheme.outlineVariant;
      foregroundColor = colorScheme.onSurface;
      mutedColor = colorScheme.onSurfaceVariant;
      badgeIconColor = colorScheme.primary;
    }

    final displayTitle =
        note.title.trim().isNotEmpty ? note.title : AppStrings.appName;
    final timeLabel = note.displayTimeBadge ??
        TurkishDateFormatter.formatTime(previewTime ?? DateTime.now());
    final bodyFontSize =
        compact ? 15.0 : note.fontSize.clamp(14.0, 18.0).toDouble();

    final visibleTodos = settings.showCompletedTodos
        ? note.todos
        : note.todos.where((t) => !t.isCompleted).toList(growable: false);

    final cardContent = AnimatedContainer(
      duration: AppMotion.surfaceEnter,
      curve: AppMotion.surfaceEnterCurve,
      padding: const EdgeInsets.all(AppSpacing.gutterLg),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppRadii.borderXl,
        border: Border.all(
          color: borderColor,
          width: AppSpacing.borderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                Icons.sticky_note_2_outlined,
                size: 18,
                color: badgeIconColor,
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Expanded(
                child: Text(
                  displayTitle,
                  style: context.textTheme.titleMedium?.copyWith(
                    color: foregroundColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (settings.showTimeBadge) ...[
                const SizedBox(width: AppSpacing.gutterSm),
                Text(
                  timeLabel,
                  style: context.kilitTheme.monoSmall.copyWith(
                    color: mutedColor,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          if (note.segments.isNotEmpty)
            LockStyledNoteText(
              segments: note.segments,
              alignment: note.alignment,
              fontSize: bodyFontSize,
              baseColor: foregroundColor.withValues(alpha: 0.95),
              onGlass: isTransparent,
              showCompletedTodos: settings.showCompletedTodos,
              maxLines: compact ? 2 : null,
            )
          else if (note.todos.isEmpty)
            Text(
              AppStrings.bodyHint,
              style: context.textTheme.bodyMedium?.copyWith(
                fontSize: bodyFontSize,
                color: mutedColor,
              ),
              maxLines: compact ? 2 : null,
              overflow:
                  compact ? TextOverflow.ellipsis : TextOverflow.visible,
            ),
          if (!compact && visibleTodos.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.gutterMd),
            Divider(
              color: isTransparent
                  ? foregroundColor.withValues(alpha: 0.2)
                  : colorScheme.outlineVariant,
            ),
            const SizedBox(height: AppSpacing.gutterSm),
            for (var i = 0; i < visibleTodos.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.gutterSm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    visibleTodos[i].isCompleted
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: bodyFontSize * 1.25,
                    color: visibleTodos[i].isCompleted
                        ? (isTransparent
                            ? foregroundColor.withValues(alpha: 0.72)
                            : colorScheme.secondary)
                        : foregroundColor.withValues(alpha: 0.9),
                  ),
                  const SizedBox(width: AppSpacing.gutterSm),
                  Expanded(
                    child: Text(
                      visibleTodos[i].text.isNotEmpty
                          ? visibleTodos[i].text
                          : AppStrings.newTodoPlaceholder,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: visibleTodos[i].isCompleted
                            ? foregroundColor.withValues(alpha: 0.72)
                            : foregroundColor,
                        decoration: visibleTodos[i].isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );

    if (isTransparent && settings.isFrostedGlassEnabled) {
      return ClipRRect(
        borderRadius: AppRadii.borderXl,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: cardContent,
        ),
      );
    }

    return ClipRRect(
      borderRadius: AppRadii.borderXl,
      child: cardContent,
    );
  }
}
