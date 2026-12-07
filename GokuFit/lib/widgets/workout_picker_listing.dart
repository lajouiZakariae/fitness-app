import 'package:material_ui/material_ui.dart';

import '../models/workout.dart';
import 'workout_picker_item.dart';

class WorkoutPickerListing extends StatelessWidget {
  const WorkoutPickerListing({
    required this.workouts,
    required this.onChoose,
    required this.enabled,
    super.key,
  });

  final List<Workout> workouts;
  final ValueChanged<Workout> onChoose;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (workouts.isEmpty) {
      return const Center(child: Text('No workouts match your search.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      itemCount: workouts.length,
      itemBuilder: (context, index) {
        final workout = workouts[index];
        return WorkoutPickerItem(
          workout: workout,
          enabled: enabled,
          onChoose: () => onChoose(workout),
        );
      },
    );
  }
}
