import 'package:material_ui/material_ui.dart';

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
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.orange)),
      routerConfig: appRouter,
    );
  }
}
