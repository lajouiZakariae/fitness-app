import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/session.dart';
import '../state/session_controller.dart';
import '../widgets/session_rest_timer.dart';
import '../widgets/session_sets_listing.dart';

class SessionExerciseDetailsScreen extends StatefulWidget {
  const SessionExerciseDetailsScreen({
    required this.sessionId,
    required this.sessionExerciseId,
    super.key,
  });

  final int sessionId;
  final int sessionExerciseId;

  @override
  State<SessionExerciseDetailsScreen> createState() =>
      _SessionExerciseDetailsScreenState();
}

class _SessionExerciseDetailsScreenState
    extends State<SessionExerciseDetailsScreen> {
  final Map<int, TextEditingController> _reps = {};
  final Map<int, TextEditingController> _weights = {};

  @override
  void initState() {
    super.initState();
    sessionController.load(widget.sessionId);
  }

  @override
  void dispose() {
    for (final controller in _reps.values) {
      controller.dispose();
    }
    for (final controller in _weights.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _repsFor(SessionSet set) => _reps.putIfAbsent(
    set.id,
    () => TextEditingController(text: set.targetReps.toString()),
  );

  TextEditingController _weightFor(SessionSet set) => _weights.putIfAbsent(
    set.id,
    () => TextEditingController(text: set.weight?.toString() ?? ''),
  );

  void _message(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _saveReps(SessionSet set) async {
    final controller = _repsFor(set);
    final reps = int.tryParse(controller.text.trim());
    if (reps == null || reps < 1) {
      controller.text = set.targetReps.toString();
      _message('Enter a whole number of reps greater than zero.');
      return;
    }
    try {
      await sessionController.saveReps(set.id, reps);
    } catch (_) {
      _message('Could not save reps.');
    }
  }

  double? _parseWeight(String value) {
    final normalized = value.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return null;
    final weight = double.tryParse(normalized);
    if (weight == null || !weight.isFinite || weight < 0) {
      throw const FormatException();
    }
    return weight;
  }

  Future<void> _saveWeight(SessionSet set) async {
    try {
      await sessionController.saveWeight(
        setId: set.id,
        completed: set.completed,
        weight: _parseWeight(_weightFor(set).text),
      );
    } on FormatException {
      _weightFor(set).text = set.weight?.toString() ?? '';
      _message('Enter a valid weight in kilograms.');
    } catch (_) {
      _message('Could not save the weight.');
    }
  }

  Future<void> _toggle(SessionExercise exercise, SessionSet set) async {
    try {
      await sessionController.toggleSet(
        setId: set.id,
        currentlyCompleted: set.completed,
        weight: _parseWeight(_weightFor(set).text),
        restSeconds: exercise.restSeconds,
      );
    } on FormatException {
      _message('Enter a valid weight in kilograms.');
    } catch (_) {
      _message('Could not update this set.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: sessionController,
      builder: (context, _) {
        final session = sessionController.session;
        if (sessionController.loading && session?.id != widget.sessionId) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final exercise = session?.exercises
            .where((item) => item.id == widget.sessionExerciseId)
            .firstOrNull;
        if (session == null ||
            session.id != widget.sessionId ||
            exercise == null) {
          return Scaffold(
            appBar: AppBar(
              leading: BackButton(onPressed: () => context.pop()),
              title: const Text('Exercise details'),
            ),
            body: Center(
              child: Text(sessionController.error ?? 'Exercise not found.'),
            ),
          );
        }

        final editable = session.isInProgress;
        final timerVisible =
            session.restStartedAt != null && session.restDurationSeconds > 0;
        return Scaffold(
          appBar: AppBar(
            leading: BackButton(onPressed: () => context.pop()),
            title: Text(exercise.exerciseName),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(28),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(exercise.muscle),
              ),
            ),
          ),
          body: Stack(
            children: [
              ListView(
                padding: EdgeInsets.fromLTRB(
                  16,
                  12,
                  16,
                  timerVisible ? 150 : 32,
                ),
                children: [
                  Row(
                    children: const [
                      Expanded(flex: 1, child: Text('SET')),
                      Expanded(flex: 2, child: Text('REPS')),
                      Expanded(flex: 3, child: Text('WEIGHT (KG)')),
                      SizedBox(width: 48),
                    ],
                  ),
                  SessionSetsListing(
                    exercise: exercise,
                    editable: editable,
                    repsControllerFor: _repsFor,
                    weightControllerFor: _weightFor,
                    onRepsSave: _saveReps,
                    onWeightSave: _saveWeight,
                    onToggle: (set) => _toggle(exercise, set),
                  ),
                  if (editable) ...[
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () => sessionController.addSet(exercise.id),
                      child: const Text('Add set'),
                    ),
                    OutlinedButton(
                      onPressed: exercise.sets.isEmpty
                          ? null
                          : () => sessionController.removeLastSet(exercise.id),
                      child: const Text('Remove last set'),
                    ),
                  ],
                  const SizedBox(height: 12),
                  const Text('Changes save when you finish editing a field.'),
                ],
              ),
              if (timerVisible)
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 8,
                  child: SessionRestTimer(session: session),
                ),
            ],
          ),
        );
      },
    );
  }
}
