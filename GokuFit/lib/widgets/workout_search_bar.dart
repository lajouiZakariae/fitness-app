import 'package:material_ui/material_ui.dart';

class WorkoutSearchBar extends StatelessWidget {
  const WorkoutSearchBar({required this.onChanged, super.key});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    decoration: const InputDecoration(
      labelText: 'Search workouts',
      prefixIcon: Icon(Icons.search),
    ),
    onChanged: onChanged,
  );
}
