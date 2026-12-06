import 'package:material_ui/material_ui.dart';

import '../models/workout.dart';
import 'workout_listing_item.dart';

class WorkoutsListing extends StatelessWidget {
  const WorkoutsListing({
    required this.workouts,
    required this.onOpen,
    required this.onDelete,
    super.key,
  });

  final List<Workout> workouts;
  final ValueChanged<Workout> onOpen;
  final ValueChanged<Workout> onDelete;

  @override
  Widget build(BuildContext context) {
    if (workouts.isEmpty) {
      return const Center(child: Text('No workouts yet.'));
    }

    return ListView.builder(
      itemCount: workouts.length,
      itemBuilder: (context, index) {
        final workout = workouts[index];
        return WorkoutListingItem(
          workout: workout,
          onOpen: () => onOpen(workout),
          onDelete: () => onDelete(workout),
        );
      },
    );
  }
}
