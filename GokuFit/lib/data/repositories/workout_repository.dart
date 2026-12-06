import 'package:sqflite/sqflite.dart';

import '../../models/workout.dart';

class WorkoutRepository {
  const WorkoutRepository(this._database);

  final Future<Database> _database;

  Future<List<Workout>> getAllWorkouts() async {
    final db = await _database;
    final rows = await db.rawQuery('''
      SELECT w.id, w.name, COUNT(we.id) AS exercise_count
      FROM workouts w
      LEFT JOIN workout_exercises we ON we.workout_id = w.id
      GROUP BY w.id
      ORDER BY w.created_at DESC
    ''');
    return rows
        .map(
          (row) => Workout(
            id: row['id']! as int,
            name: row['name']! as String,
            exerciseCount: row['exercise_count']! as int,
          ),
        )
        .toList(growable: false);
  }

  Future<List<Workout>> getRecentWorkouts({int limit = 3}) async {
    final db = await _database;
    final rows = await db.rawQuery(
      '''
      SELECT w.id, w.name, COUNT(we.id) AS exercise_count
      FROM workouts w
      LEFT JOIN workout_exercises we ON we.workout_id = w.id
      GROUP BY w.id
      ORDER BY w.created_at DESC
      LIMIT ?
    ''',
      [limit],
    );
    return rows
        .map(
          (row) => Workout(
            id: row['id']! as int,
            name: row['name']! as String,
            exerciseCount: row['exercise_count']! as int,
          ),
        )
        .toList(growable: false);
  }

  Future<List<WorkoutExercise>> getWorkoutExercises(int workoutId) async {
    final db = await _database;
    final rows = await db.rawQuery(
      '''
      SELECT we.id, we.exercise_id, e.name, e.muscle, we.position,
             we.sets, we.reps, we.rest_seconds
      FROM workout_exercises we
      JOIN exercises e ON e.id = we.exercise_id
      WHERE we.workout_id = ?
      ORDER BY we.position
    ''',
      [workoutId],
    );
    return rows
        .map(
          (row) => WorkoutExercise(
            id: row['id']! as int,
            exerciseId: row['exercise_id']! as int,
            name: row['name']! as String,
            muscle: row['muscle']! as String,
            position: row['position']! as int,
            sets: row['sets']! as int,
            reps: row['reps']! as int,
            restSeconds: row['rest_seconds']! as int,
          ),
        )
        .toList(growable: false);
  }

  Future<Workout?> getWorkout(int id) async {
    final db = await _database;
    final rows = await db.rawQuery(
      '''
      SELECT w.id, w.name, COUNT(we.id) AS exercise_count
      FROM workouts w
      LEFT JOIN workout_exercises we ON we.workout_id = w.id
      WHERE w.id = ?
      GROUP BY w.id
    ''',
      [id],
    );
    if (rows.isEmpty) return null;
    final row = rows.first;
    return Workout(
      id: row['id']! as int,
      name: row['name']! as String,
      exerciseCount: row['exercise_count']! as int,
    );
  }

  Future<void> saveWorkout({
    int? id,
    required String name,
    required List<WorkoutExercise> exercises,
  }) async {
    final db = await _database;
    await db.transaction((transaction) async {
      var workoutId = id;
      if (workoutId == null) {
        workoutId = await transaction.insert('workouts', {'name': name.trim()});
      } else {
        final changed = await transaction.update(
          'workouts',
          {'name': name.trim()},
          where: 'id = ?',
          whereArgs: [workoutId],
        );
        if (changed == 0) throw StateError('Workout not found.');
        await transaction.delete(
          'workout_exercises',
          where: 'workout_id = ?',
          whereArgs: [workoutId],
        );
      }

      for (var index = 0; index < exercises.length; index++) {
        final exercise = exercises[index];
        await transaction.insert('workout_exercises', {
          'workout_id': workoutId,
          'exercise_id': exercise.exerciseId,
          'position': index,
          'sets': exercise.sets,
          'reps': exercise.reps,
          'rest_seconds': exercise.restSeconds,
        });
      }
    });
  }

  Future<int> deleteWorkout(int id) async {
    final db = await _database;
    return db.delete('workouts', where: 'id = ?', whereArgs: [id]);
  }
}
