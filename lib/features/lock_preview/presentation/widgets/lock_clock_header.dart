import 'package:kilit_notum/core/constants/app_strings.dart';
import 'package:kilit_notum/core/theme/app_spacing.dart';
import 'package:kilit_notum/core/theme/app_theme_extension.dart';
import 'package:kilit_notum/core/utils/turkish_date_formatter.dart';
import 'package:kilit_notum/core/widgets/app_icon_button.dart';
import 'package:material_ui/material_ui.dart';

/// Kilit ekranı önizlemesinin üst bölümündeki geri tuşu, kilit ikonu, tarih ve saat başlığı.
class LockClockHeader extends StatelessWidget {
  const LockClockHeader({
    super.key,
    required this.dateTime,
    required this.onBack,
  });

  final DateTime dateTime;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final overlayColor = isDark ? colorScheme.onSurface : colorScheme.onPrimary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            AppIconButton(
              icon: Icons.arrow_back_rounded,
              tooltip: AppStrings.backTooltip,
              iconColor: overlayColor,
              onPressed: onBack,
            ),
            const SizedBox(width: AppSpacing.gutterXs),
            Text(
              AppStrings.appName,
              style: context.textTheme.labelSmall?.copyWith(
                color: overlayColor.withValues(alpha: 0.9),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.gutterMd),
        Icon(
          Icons.lock_outline_rounded,
          size: 22,
          color: overlayColor.withValues(alpha: 0.9),
        ),
        const SizedBox(height: AppSpacing.gutterXs),
        Text(
          TurkishDateFormatter.formatLockScreenDate(dateTime),
          style: context.textTheme.labelLarge?.copyWith(
            color: overlayColor.withValues(alpha: 0.9),
          ),
        ),
        Text(
          TurkishDateFormatter.formatTime(dateTime),
          style: context.kilitTheme.displayMobile.copyWith(
            color: overlayColor,
          ),
        ),
      ],
    );
  }
}
