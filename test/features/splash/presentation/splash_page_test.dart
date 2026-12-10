import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kilit_notum/core/constants/app_strings.dart';
import 'package:kilit_notum/core/theme/app_theme.dart';
import 'package:kilit_notum/features/splash/presentation/pages/splash_page.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('SplashPage renders brand content and triggers onCompleted', (
    tester,
  ) async {
    var completed = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: SplashPage(
          displayDuration: const Duration(milliseconds: 50),
          onCompleted: () => completed = true,
        ),
      ),
    );

    expect(find.text(AppStrings.appName), findsOneWidget);
    expect(find.text(AppStrings.splashTagline), findsOneWidget);
    expect(find.text(AppStrings.splashReadyBadge), findsNothing);
    expect(completed, isFalse);

    await tester.pump(const Duration(milliseconds: 60));
    expect(completed, isTrue);
  });

  testWidgets('SplashPage renders properly in dark theme', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: SplashPage(
          displayDuration: const Duration(milliseconds: 10),
          onCompleted: () {},
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 20));
    expect(find.text(AppStrings.appName), findsOneWidget);
  });
}
