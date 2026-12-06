import 'package:material_ui/material_ui.dart';

import '../models/exercise.dart';

class ExercisePickerItem extends StatelessWidget {
  const ExercisePickerItem({
    required this.exercise,
    required this.onChoose,
    required this.enabled,
    super.key,
  });

  final Exercise exercise;
  final VoidCallback onChoose;
  final bool enabled;

  @override
  Widget build(BuildContext context) => ListTile(
    enabled: enabled,
    title: Text(exercise.name),
    subtitle: Text(exercise.muscle),
    trailing: const Icon(Icons.chevron_right),
    onTap: onChoose,
  );
}
