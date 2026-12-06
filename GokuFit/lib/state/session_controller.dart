import 'package:flutter/foundation.dart';

import '../data/app_database.dart';
import '../data/repositories/session_repository.dart';
import '../models/exercise.dart';
import '../models/session.dart';

final sessionController = SessionController(
  SessionRepository(AppDatabase.instance),
);

class SessionController extends ChangeNotifier {
  SessionController(this._repository);

  final SessionRepository _repository;
  WorkoutSession? session;
  bool loading = false;
  String? error;

  Future<void> load(int sessionId, {bool force = false}) async {
    if (!force && session?.id == sessionId) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      session = await _repository.getSession(sessionId);
      if (session == null) error = 'Session not found.';
    } catch (_) {
      error = 'Could not load this workout session.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    final id = session?.id;
    if (id == null) return;
    try {
      session = await _repository.getSession(id);
      notifyListeners();
    } catch (_) {
      error = 'Could not refresh this workout session.';
      notifyListeners();
    }
  }

  Future<int> startSession(int workoutId) async {
    final active = await _repository.getActiveSession();
    if (active != null) throw StateError('An active session already exists.');
    final id = await _repository.startSession(workoutId);
    await load(id, force: true);
    return id;
  }

  Future<WorkoutSession?> getActiveSession() => _repository.getActiveSession();

  Future<void> toggleSet({
    required int setId,
    required bool currentlyCompleted,
    required double? weight,
    required int restSeconds,
  }) async {
    final current = session;
    if (current == null || !current.isInProgress) return;
    final nextCompleted = !currentlyCompleted;
    await _repository.updateSet(
      setId: setId,
      completed: nextCompleted,
      weight: weight,
    );
    if (nextCompleted && restSeconds > 0) {
      await _repository.setRestTimer(current.id, restSeconds);
    } else if (!nextCompleted && current.restStartedAt != null) {
      await _repository.clearRestTimer(current.id);
    }
    await refresh();
  }

  Future<void> saveWeight({
    required int setId,
    required bool completed,
    required double? weight,
  }) async {
    await _repository.updateSet(
      setId: setId,
      completed: completed,
      weight: weight,
    );
    await refresh();
  }

  Future<void> saveReps(int setId, int reps) async {
    await _repository.updateSetReps(setId, reps);
    await refresh();
  }

  Future<void> addSet(int sessionExerciseId) async {
    await _repository.addSet(sessionExerciseId);
    await refresh();
  }

  Future<void> removeLastSet(int sessionExerciseId) async {
    await _repository.removeLastSet(sessionExerciseId);
    await refresh();
  }

  Future<void> addExercise(int sessionId, Exercise exercise) async {
    await _repository.addExercise(sessionId, exercise);
    await refresh();
  }

  Future<void> replaceExercise(int sessionExerciseId, Exercise exercise) async {
    await _repository.replaceExercise(sessionExerciseId, exercise);
    await refresh();
  }

  Future<void> removeExercise(int sessionId, int sessionExerciseId) async {
    await _repository.removeExercise(sessionId, sessionExerciseId);
    await refresh();
  }

  Future<void> skipRest() async {
    final id = session?.id;
    if (id == null) return;
    await _repository.clearRestTimer(id);
    await refresh();
  }

  Future<void> clearExpiredRest() async {
    final current = session;
    if (current == null || current.restStartedAt == null) return;
    await _repository.clearRestTimer(current.id);
    await refresh();
  }

  Future<void> completeSession() async {
    final id = session?.id;
    if (id == null) return;
    await _repository.completeSession(id);
    await refresh();
  }

  Future<void> deleteSession() async {
    final id = session?.id;
    if (id == null) return;
    await _repository.deleteSession(id);
    session = null;
    notifyListeners();
  }
}
