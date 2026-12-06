import 'package:material_ui/material_ui.dart';

class ExerciseSearchBar extends StatelessWidget {
  const ExerciseSearchBar({required this.onChanged, super.key});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    decoration: const InputDecoration(
      labelText: 'Search exercises',
      prefixIcon: Icon(Icons.search),
    ),
    onChanged: onChanged,
  );
}
