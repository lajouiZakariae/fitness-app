class Workout {
  const Workout({
    required this.id,
    required this.name,
    required this.exerciseCount,
  });

  final int id;
  final String name;
  final int exerciseCount;
}

class WorkoutExercise {
  const WorkoutExercise({
    required this.id,
    required this.exerciseId,
    required this.name,
    required this.muscle,
    required this.position,
    required this.sets,
    required this.reps,
    required this.restSeconds,
  });

  final int id;
  final int exerciseId;
  final String name;
  final String muscle;
  final int position;
  final int sets;
  final int reps;
  final int restSeconds;
}
