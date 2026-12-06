import 'package:material_ui/material_ui.dart';

import '../models/session.dart';
import 'session_exercise_listing_item.dart';

class SessionExercisesListing extends StatelessWidget {
  const SessionExercisesListing({
    required this.exercises,
    required this.onOpen,
    required this.onReplace,
    required this.onRemove,
    super.key,
  });

  final List<SessionExercise> exercises;
  final ValueChanged<SessionExercise> onOpen;
  final ValueChanged<SessionExercise> onReplace;
  final ValueChanged<SessionExercise> onRemove;

  @override
  Widget build(BuildContext context) {
    if (exercises.isEmpty) {
      return const Center(child: Text('No exercises in this session.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      itemCount: exercises.length,
      itemBuilder: (context, index) {
        final exercise = exercises[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: SessionExerciseListingItem(
            exercise: exercise,
            onOpen: () => onOpen(exercise),
            onReplace: () => onReplace(exercise),
            onRemove: () => onRemove(exercise),
          ),
        );
      },
    );
  }
}
