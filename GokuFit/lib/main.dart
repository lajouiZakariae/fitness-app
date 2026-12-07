import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'router.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GokuFitApp());
}

class GokuFitApp extends StatelessWidget {
  const GokuFitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'GokuFit',
      theme: AppTheme.dark,
      routerConfig: appRouter,
    );
  }
}
