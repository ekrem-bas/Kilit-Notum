import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:kilit_not/core/constants/editor_constants.dart';
import 'package:kilit_not/core/router/app_routes.dart';
import 'package:kilit_not/core/theme/app_motion.dart';
import 'package:kilit_not/core/theme/app_spacing.dart';
import 'package:kilit_not/features/splash/presentation/widgets/splash_brand_section.dart';
import 'package:kilit_not/features/splash/presentation/widgets/splash_ready_footer.dart';
import 'package:material_ui/material_ui.dart';

/// Uygulama açılış ekranı; kısa bir geçişin ardından ana ekrana yönlendirir.
class SplashPage extends StatefulWidget {
  const SplashPage({
    super.key,
    this.displayDuration,
    this.onCompleted,
  });

  final Duration? displayDuration;
  final VoidCallback? onCompleted;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  Timer? _navigationTimer;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => _visible = true);
      }
    });

    final duration = widget.displayDuration ?? EditorConstants.splashMinDuration;
    _navigationTimer = Timer(duration, _handleCompleted);
  }

  void _handleCompleted() {
    if (!mounted) return;
    if (widget.onCompleted != null) {
      widget.onCompleted!();
      return;
    }
    context.go(AppRoutes.home);
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pageMargin,
            vertical: AppSpacing.section,
          ),
          child: AnimatedOpacity(
            opacity: _visible ? 1 : 0,
            duration: AppMotion.surfaceEnter,
            curve: AppMotion.surfaceEnterCurve,
            child: const SizedBox.expand(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(height: AppSpacing.gutterSm),
                  SplashBrandSection(),
                  Padding(
                    padding: EdgeInsets.only(bottom: AppSpacing.gutterSm),
                    child: SplashReadyFooter(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
