import 'package:material_ui/material_ui.dart';

import '../models/session.dart';

class SessionExerciseListingItem extends StatelessWidget {
  const SessionExerciseListingItem({
    required this.exercise,
    required this.onOpen,
    required this.onReplace,
    required this.onRemove,
    super.key,
  });

  final SessionExercise exercise;
  final VoidCallback onOpen;
  final VoidCallback onReplace;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final completed = exercise.sets.where((set) => set.completed).length;
    return Card(
      child: ListTile(
        onTap: onOpen,
        title: Text(exercise.exerciseName),
        subtitle: Text(
          '${exercise.muscle} · $completed/${exercise.sets.length} sets',
        ),
        trailing: Wrap(
          children: [
            IconButton(
              tooltip: 'Change exercise',
              onPressed: onReplace,
              icon: const Icon(Icons.swap_horiz),
            ),
            IconButton(
              tooltip: 'Remove exercise',
              onPressed: onRemove,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
      ),
    );
  }
}
