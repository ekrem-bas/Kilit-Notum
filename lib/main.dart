import 'package:kilit_not/app.dart';
import 'package:kilit_not/core/di/injection.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const KilitNotApp());
}
