import 'package:material_ui/material_ui.dart';

import '../models/exercise.dart';
import 'exercises_listing_item.dart';

class ExercisesListing extends StatelessWidget {
  const ExercisesListing({
    required this.exercises,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final List<Exercise> exercises;
  final ValueChanged<Exercise> onEdit;
  final ValueChanged<Exercise> onDelete;

  @override
  Widget build(BuildContext context) {
    if (exercises.isEmpty) {
      return const Center(child: Text('No exercises found.'));
    }

    return ListView.builder(
      itemCount: exercises.length,
      itemBuilder: (context, index) {
        final exercise = exercises[index];
        return ExercisesListingItem(
          exercise: exercise,
          onEdit: () => onEdit(exercise),
          onDelete: () => onDelete(exercise),
        );
      },
    );
  }
}
