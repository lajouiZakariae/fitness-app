import 'package:material_ui/material_ui.dart';

import '../models/exercise.dart';

class ExercisesListingItem extends StatelessWidget {
  const ExercisesListingItem({
    required this.exercise,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final Exercise exercise;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(exercise.name),
      subtitle: Text(exercise.muscle),
      trailing: Wrap(
        spacing: 4,
        children: [
          IconButton(
            tooltip: 'Edit exercise',
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete exercise',
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}
