class SessionSet {
  const SessionSet({
    required this.id,
    required this.setNumber,
    required this.targetReps,
    required this.weight,
    required this.completed,
    required this.completedAt,
  });

  final int id;
  final int setNumber;
  final int targetReps;
  final double? weight;
  final bool completed;
  final String? completedAt;
}

class SessionExercise {
  const SessionExercise({
    required this.id,
    required this.exerciseId,
    required this.exerciseName,
    required this.muscle,
    required this.position,
    required this.restSeconds,
    required this.sets,
  });

  final int id;
  final int? exerciseId;
  final String exerciseName;
  final String muscle;
  final int position;
  final int restSeconds;
  final List<SessionSet> sets;
}

class WorkoutSession {
  const WorkoutSession({
    required this.id,
    required this.workoutId,
    required this.workoutName,
    required this.status,
    required this.startedAt,
    required this.completedAt,
    required this.restStartedAt,
    required this.restDurationSeconds,
    required this.exercises,
  });

  final int id;
  final int? workoutId;
  final String workoutName;
  final String status;
  final String startedAt;
  final String? completedAt;
  final String? restStartedAt;
  final int restDurationSeconds;
  final List<SessionExercise> exercises;

  bool get isInProgress => status == 'in_progress';
  int get totalSets =>
      exercises.fold(0, (count, exercise) => count + exercise.sets.length);
  int get completedSets => exercises.fold(
    0,
    (count, exercise) =>
        count + exercise.sets.where((set) => set.completed).length,
  );
}

class CompletedSession {
  const CompletedSession({
    required this.id,
    required this.workoutName,
    required this.completedAt,
    required this.completedSets,
  });

  final int id;
  final String workoutName;
  final String? completedAt;
  final int completedSets;
}
