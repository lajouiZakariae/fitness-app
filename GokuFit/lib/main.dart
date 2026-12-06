import 'package:material_ui/material_ui.dart';

import 'screens/exercises_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GokuFitApp());
}

class GokuFitApp extends StatelessWidget {
  const GokuFitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GokuFit',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.orange)),
      home: const ExercisesScreen(),
    );
  }
}
