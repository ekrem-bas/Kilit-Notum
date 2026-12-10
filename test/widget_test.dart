import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kilit_notum/core/constants/app_strings.dart';
import 'package:kilit_notum/core/theme/app_colors.dart';
import 'package:kilit_notum/core/theme/app_theme.dart';
import 'package:kilit_notum/core/theme/app_theme_extension.dart';
import 'package:kilit_notum/core/widgets/app_primary_button.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('AppTheme.light and AppTheme.dark provide KilitNotThemeExtension', () {
    final lightExt = AppTheme.light.extension<KilitNotThemeExtension>();
    final darkExt = AppTheme.dark.extension<KilitNotThemeExtension>();

    expect(lightExt, isNotNull);
    expect(darkExt, isNotNull);
    expect(lightExt!.inkTerracotta, AppColors.inkTerracotta);
    expect(darkExt!.inkTerracotta, AppColors.inkTerracottaDark);
    expect(AppTheme.light.colorScheme.surface, const Color(0xFFFDF9F3));
    expect(AppTheme.dark.colorScheme.surface, const Color(0xFF141310));
  });

  testWidgets('AppPrimaryButton renders label and handles tap', (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: AppPrimaryButton(
            label: AppStrings.save,
            icon: Icons.check,
            onPressed: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text(AppStrings.save), findsOneWidget);
    await tester.tap(find.text(AppStrings.save));
    expect(tapped, isTrue);
  });
}
