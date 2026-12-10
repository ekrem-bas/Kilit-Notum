import 'package:kilit_notum/app.dart';
import 'package:kilit_notum/core/di/injection.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const KilitNotApp());
}
