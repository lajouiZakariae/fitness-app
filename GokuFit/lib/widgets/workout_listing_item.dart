import 'package:material_ui/material_ui.dart';

import '../models/workout.dart';

class WorkoutListingItem extends StatelessWidget {
  const WorkoutListingItem({
    required this.workout,
    required this.onOpen,
    required this.onDelete,
    super.key,
  });

  final Workout workout;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onOpen,
      title: Text(workout.name),
      subtitle: Text('${workout.exerciseCount} exercises'),
      trailing: Wrap(
        children: [
          IconButton(
            tooltip: 'Edit workout',
            onPressed: onOpen,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete workout',
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}
