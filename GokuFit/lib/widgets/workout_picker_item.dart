import 'package:material_ui/material_ui.dart';

import '../models/workout.dart';

class WorkoutPickerItem extends StatelessWidget {
  const WorkoutPickerItem({
    required this.workout,
    required this.onChoose,
    required this.enabled,
    super.key,
  });

  final Workout workout;
  final VoidCallback onChoose;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      enabled: enabled,
      onTap: onChoose,
      title: Text(workout.name),
      subtitle: Text('${workout.exerciseCount} exercises'),
      trailing: const Icon(Icons.chevron_right),
    ),
  );
}
