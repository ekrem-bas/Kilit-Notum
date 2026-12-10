import 'package:kilit_notum/core/constants/app_strings.dart';
import 'package:kilit_notum/core/theme/app_radii.dart';
import 'package:kilit_notum/core/theme/app_spacing.dart';
import 'package:kilit_notum/core/theme/app_theme_extension.dart';
import 'package:kilit_notum/core/utils/turkish_date_formatter.dart';
import 'package:kilit_notum/core/widgets/app_icon_button.dart';
import 'package:material_ui/material_ui.dart';

/// Editör üst bilgi satırı: güncel Türkçe tarih, opsiyonel saat seçici, font boyutu ve temizle.
class NoteMetaRow extends StatelessWidget {
  const NoteMetaRow({
    super.key,
    required this.date,
    required this.fontSize,
    required this.reminderTime,
    required this.canClear,
    required this.onPickReminderTime,
    required this.onClearReminderTime,
    required this.onClearNote,
  });

  final DateTime date;
  final double fontSize;
  final String? reminderTime;
  final bool canClear;
  final VoidCallback onPickReminderTime;
  final VoidCallback onClearReminderTime;
  final VoidCallback onClearNote;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final hasReminder = reminderTime != null && reminderTime!.isNotEmpty;

    return Row(
      children: [
        Expanded(
          child: Text(
            TurkishDateFormatter.formatEditorDate(date),
            style: context.textTheme.labelSmall?.copyWith(fontSize: 13),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Material(
          color: colorScheme.surfaceContainer,
          borderRadius: AppRadii.borderMd,
          child: InkWell(
            canRequestFocus: false,
            onTap: onPickReminderTime,
            borderRadius: AppRadii.borderMd,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 38),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutterMd,
                  vertical: AppSpacing.gutterSm,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 18,
                      color: hasReminder
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.gutterXs),
                    Text(
                      hasReminder ? reminderTime! : AppStrings.addReminderTime,
                      style: hasReminder
                          ? context.kilitTheme.monoSmall.copyWith(
                              fontSize: 14,
                              color: colorScheme.primary,
                            )
                          : context.textTheme.labelLarge?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                    ),
                    if (hasReminder) ...[
                      const SizedBox(width: AppSpacing.gutterXs),
                      InkWell(
                        canRequestFocus: false,
                        onTap: onClearReminderTime,
                        borderRadius: AppRadii.borderFull,
                        child: Padding(
                          padding: const EdgeInsets.all(2),
                          child: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.gutterSm),
        Container(
          constraints: const BoxConstraints(minHeight: 38),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutterMd,
            vertical: AppSpacing.gutterSm,
          ),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainer,
            borderRadius: AppRadii.borderMd,
          ),
          child: Text(
            '${fontSize.round()}px',
            style: context.kilitTheme.monoSmall.copyWith(fontSize: 14),
          ),
        ),
        if (canClear) ...[
          const SizedBox(width: AppSpacing.gutterSm),
          DecoratedBox(
            decoration: BoxDecoration(
              color: colorScheme.errorContainer.withValues(alpha: 0.4),
              borderRadius: AppRadii.borderMd,
            ),
            child: AppIconButton(
              icon: Icons.delete_outline_rounded,
              tooltip: AppStrings.clearNote,
              iconSize: 22,
              size: 38,
              iconColor: colorScheme.error,
              onPressed: onClearNote,
            ),
          ),
        ],
      ],
    );
  }
}
