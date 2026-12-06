import 'package:sqflite/sqflite.dart';

import '../../models/exercise.dart';
import '../../models/session.dart';

class SessionRepository {
  const SessionRepository(this._database);

  final Future<Database> _database;

  Future<WorkoutSession?> getSession(int id) async {
    final db = await _database;
    final rows = await db.query(
      'sessions',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final session = rows.first;
    final exerciseRows = await db.query(
      'session_exercises',
      where: 'session_id = ?',
      whereArgs: [id],
      orderBy: 'position',
    );
    final exercises = <SessionExercise>[];
    for (final row in exerciseRows) {
      final setRows = await db.query(
        'session_sets',
        where: 'session_exercise_id = ?',
        whereArgs: [row['id']],
        orderBy: 'set_number',
      );
      exercises.add(_sessionExercise(row, setRows));
    }
    return WorkoutSession(
      id: session['id']! as int,
      workoutId: session['workout_id'] as int?,
      workoutName: session['workout_name']! as String,
      status: session['status']! as String,
      startedAt: session['started_at']! as String,
      completedAt: session['completed_at'] as String?,
      restStartedAt: session['rest_started_at'] as String?,
      restDurationSeconds: session['rest_duration_seconds']! as int,
      exercises: exercises,
    );
  }

  Future<WorkoutSession?> getActiveSession() async {
    final db = await _database;
    final rows = await db.query(
      'sessions',
      columns: ['id'],
      where: "status = 'in_progress'",
      orderBy: 'started_at DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return getSession(rows.first['id']! as int);
  }

  Future<List<CompletedSession>> getCompletedSessions() async {
    final db = await _database;
    final rows = await db.rawQuery('''
      SELECT s.id, s.workout_name, s.completed_at,
             COALESCE(SUM(ss.completed), 0) AS completed_sets
      FROM sessions s
      LEFT JOIN session_exercises se ON se.session_id = s.id
      LEFT JOIN session_sets ss ON ss.session_exercise_id = se.id
      WHERE s.status = 'completed'
      GROUP BY s.id
      ORDER BY COALESCE(s.completed_at, s.started_at) DESC, s.id DESC
    ''');
    return rows
        .map(
          (row) => CompletedSession(
            id: row['id']! as int,
            workoutName: row['workout_name']! as String,
            completedAt: row['completed_at'] as String?,
            completedSets: row['completed_sets']! as int,
          ),
        )
        .toList(growable: false);
  }

  Future<int> startSession(int workoutId) async {
    final db = await _database;
    return db.transaction((transaction) async {
      final activeRows = await transaction.query(
        'sessions',
        columns: ['id'],
        where: "status = 'in_progress'",
        limit: 1,
      );
      if (activeRows.isNotEmpty) {
        throw StateError('An active session already exists.');
      }

      final workoutRows = await transaction.query(
        'workouts',
        where: 'id = ?',
        whereArgs: [workoutId],
        limit: 1,
      );
      if (workoutRows.isEmpty) throw StateError('Workout not found.');
      final workout = workoutRows.first;
      final plans = await transaction.rawQuery(
        '''
        SELECT we.exercise_id, we.sets, we.reps, we.rest_seconds,
               e.name, e.muscle
        FROM workout_exercises we
        JOIN exercises e ON e.id = we.exercise_id
        WHERE we.workout_id = ?
        ORDER BY we.position
      ''',
        [workoutId],
      );
      final previousRows = await transaction.query(
        'sessions',
        columns: ['id'],
        where: "workout_id = ? AND status = 'completed'",
        whereArgs: [workoutId],
        orderBy: 'completed_at DESC, started_at DESC',
        limit: 1,
      );
      final previousId = previousRows.isEmpty
          ? null
          : previousRows.first['id'] as int;
      final startedAt = DateTime.now().toUtc().toIso8601String();
      final sessionId = await transaction.insert('sessions', {
        'workout_id': workoutId,
        'workout_name': workout['name'],
        'status': 'in_progress',
        'started_at': startedAt,
      });

      for (var index = 0; index < plans.length; index++) {
        final plan = plans[index];
        final exerciseId = plan['exercise_id']! as int;
        final sessionExerciseId = await transaction.insert(
          'session_exercises',
          {
            'session_id': sessionId,
            'exercise_id': exerciseId,
            'exercise_name': plan['name'],
            'muscle': plan['muscle'],
            'position': index,
            'rest_seconds': plan['rest_seconds'],
          },
        );

        List<Map<String, Object?>> previousSets = [];
        if (previousId != null) {
          final previousExercise = await transaction.query(
            'session_exercises',
            columns: ['id'],
            where: 'session_id = ? AND exercise_id = ?',
            whereArgs: [previousId, exerciseId],
            orderBy: 'id DESC',
            limit: 1,
          );
          if (previousExercise.isNotEmpty) {
            previousSets = await transaction.query(
              'session_sets',
              columns: ['target_reps', 'weight'],
              where: 'session_exercise_id = ?',
              whereArgs: [previousExercise.first['id']],
              orderBy: 'set_number',
            );
          }
        }

        final seedSets = previousSets.isEmpty
            ? List.generate(
                plan['sets']! as int,
                (_) => {'target_reps': plan['reps'], 'weight': null},
              )
            : previousSets;
        for (var setIndex = 0; setIndex < seedSets.length; setIndex++) {
          await transaction.insert('session_sets', {
            'session_exercise_id': sessionExerciseId,
            'set_number': setIndex + 1,
            'target_reps': seedSets[setIndex]['target_reps'],
            'weight': seedSets[setIndex]['weight'],
          });
        }
      }
      return sessionId;
    });
  }

  Future<void> updateSet({
    required int setId,
    required bool completed,
    required double? weight,
  }) async {
    final db = await _database;
    await db.update(
      'session_sets',
      {
        'completed': completed ? 1 : 0,
        'weight': weight,
        'completed_at': completed
            ? DateTime.now().toUtc().toIso8601String()
            : null,
      },
      where: 'id = ?',
      whereArgs: [setId],
    );
  }

  Future<void> updateSetReps(int setId, int reps) async {
    final db = await _database;
    await db.update(
      'session_sets',
      {'target_reps': reps},
      where: 'id = ?',
      whereArgs: [setId],
    );
  }

  Future<void> addSet(int sessionExerciseId) async {
    final db = await _database;
    await db.transaction((transaction) async {
      final sets = await transaction.query(
        'session_sets',
        where: 'session_exercise_id = ?',
        whereArgs: [sessionExerciseId],
        orderBy: 'set_number',
      );
      final last = sets.isEmpty ? null : sets.last;
      await transaction.insert('session_sets', {
        'session_exercise_id': sessionExerciseId,
        'set_number': sets.isEmpty ? 1 : (last!['set_number']! as int) + 1,
        'target_reps': last?['target_reps'] ?? 1,
        'weight': last?['weight'],
      });
    });
  }

  Future<void> removeLastSet(int sessionExerciseId) async {
    final db = await _database;
    final rows = await db.query(
      'session_sets',
      columns: ['id'],
      where: 'session_exercise_id = ?',
      whereArgs: [sessionExerciseId],
      orderBy: 'set_number DESC',
      limit: 1,
    );
    if (rows.isNotEmpty) {
      await db.delete(
        'session_sets',
        where: 'id = ?',
        whereArgs: [rows.first['id']],
      );
    }
  }

  Future<void> addExercise(int sessionId, Exercise exercise) async {
    final db = await _database;
    await db.transaction((transaction) async {
      final previous = await transaction.rawQuery(
        '''
        SELECT se.id
        FROM session_exercises se
        JOIN sessions s ON s.id = se.session_id
        WHERE se.exercise_id = ? AND s.status = 'completed'
        ORDER BY s.completed_at DESC, s.started_at DESC, se.id DESC
        LIMIT 1
      ''',
        [exercise.id],
      );
      List<Map<String, Object?>> previousSets = [];
      if (previous.isNotEmpty) {
        previousSets = await transaction.query(
          'session_sets',
          columns: ['target_reps', 'weight'],
          where: 'session_exercise_id = ?',
          whereArgs: [previous.first['id']],
          orderBy: 'set_number',
        );
      }
      final position = await transaction.rawQuery(
        'SELECT COALESCE(MAX(position), -1) + 1 AS next_position FROM session_exercises WHERE session_id = ?',
        [sessionId],
      );
      final id = await transaction.insert('session_exercises', {
        'session_id': sessionId,
        'exercise_id': exercise.id,
        'exercise_name': exercise.name,
        'muscle': exercise.muscle,
        'position': position.first['next_position'],
        'rest_seconds': 90,
      });
      final seedSets = previousSets.isEmpty
          ? List.generate(3, (_) => {'target_reps': 10, 'weight': null})
          : previousSets;
      for (var index = 0; index < seedSets.length; index++) {
        await transaction.insert('session_sets', {
          'session_exercise_id': id,
          'set_number': index + 1,
          'target_reps': seedSets[index]['target_reps'],
          'weight': seedSets[index]['weight'],
        });
      }
    });
  }

  Future<void> replaceExercise(int sessionExerciseId, Exercise exercise) async {
    final db = await _database;
    await db.update(
      'session_exercises',
      {
        'exercise_id': exercise.id,
        'exercise_name': exercise.name,
        'muscle': exercise.muscle,
      },
      where: 'id = ?',
      whereArgs: [sessionExerciseId],
    );
  }

  Future<void> removeExercise(int sessionId, int sessionExerciseId) async {
    final db = await _database;
    await db.transaction((transaction) async {
      await transaction.delete(
        'session_exercises',
        where: 'id = ? AND session_id = ?',
        whereArgs: [sessionExerciseId, sessionId],
      );
      final remaining = await transaction.query(
        'session_exercises',
        columns: ['id'],
        where: 'session_id = ?',
        whereArgs: [sessionId],
        orderBy: 'position',
      );
      for (var index = 0; index < remaining.length; index++) {
        await transaction.update(
          'session_exercises',
          {'position': index},
          where: 'id = ?',
          whereArgs: [remaining[index]['id']],
        );
      }
    });
  }

  Future<void> setRestTimer(int sessionId, int seconds) async {
    final db = await _database;
    await db.update(
      'sessions',
      {
        'rest_started_at': DateTime.now().toUtc().toIso8601String(),
        'rest_duration_seconds': seconds,
      },
      where: 'id = ?',
      whereArgs: [sessionId],
    );
  }

  Future<void> clearRestTimer(int sessionId) async {
    final db = await _database;
    await db.update(
      'sessions',
      {'rest_started_at': null, 'rest_duration_seconds': 0},
      where: 'id = ?',
      whereArgs: [sessionId],
    );
  }

  Future<void> completeSession(int id) async {
    final db = await _database;
    await db.update(
      'sessions',
      {
        'status': 'completed',
        'completed_at': DateTime.now().toUtc().toIso8601String(),
        'rest_started_at': null,
        'rest_duration_seconds': 0,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteSession(int id) async {
    final db = await _database;
    await db.delete('sessions', where: 'id = ?', whereArgs: [id]);
  }

  SessionExercise _sessionExercise(
    Map<String, Object?> row,
    List<Map<String, Object?>> setRows,
  ) => SessionExercise(
    id: row['id']! as int,
    exerciseId: row['exercise_id'] as int?,
    exerciseName: row['exercise_name']! as String,
    muscle: row['muscle']! as String,
    position: row['position']! as int,
    restSeconds: row['rest_seconds']! as int,
    sets: setRows
        .map(
          (set) => SessionSet(
            id: set['id']! as int,
            setNumber: set['set_number']! as int,
            targetReps: set['target_reps']! as int,
            weight: (set['weight'] as num?)?.toDouble(),
            completed: set['completed'] == 1,
            completedAt: set['completed_at'] as String?,
          ),
        )
        .toList(growable: false),
  );
}
