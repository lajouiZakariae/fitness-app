import 'package:material_ui/material_ui.dart';

import '../models/exercise.dart';
import 'exercise_picker_item.dart';

class ExercisePickerListing extends StatelessWidget {
  const ExercisePickerListing({
    required this.exercises,
    required this.onChoose,
    required this.enabled,
    required this.hasAnyExercises,
    super.key,
  });

  final List<Exercise> exercises;
  final ValueChanged<Exercise> onChoose;
  final bool enabled;
  final bool hasAnyExercises;

  @override
  Widget build(BuildContext context) {
    if (exercises.isEmpty) {
      return Center(
        child: Text(
          hasAnyExercises
              ? 'No matching exercises.'
              : 'No exercises in your library.',
        ),
      );
    }
    return ListView.builder(
      itemCount: exercises.length,
      itemBuilder: (context, index) {
        final exercise = exercises[index];
        return ExercisePickerItem(
          exercise: exercise,
          enabled: enabled,
          onChoose: () => onChoose(exercise),
        );
      },
    );
  }
}
