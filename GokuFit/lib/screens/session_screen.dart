import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/session.dart';
import '../state/session_controller.dart';
import '../widgets/session_exercises_listing.dart';
import '../widgets/session_rest_timer.dart';

class SessionScreen extends StatefulWidget {
  const SessionScreen({required this.sessionId, super.key});

  final int sessionId;

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.sessionId > 0) {
      unawaited(sessionController.load(widget.sessionId));
    }
  }

  Future<void> _removeExercise(SessionExercise exercise) async {
    final shouldRemove = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove exercise?'),
        content: Text(
          'Remove ${exercise.exerciseName} and its sets from this session?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (shouldRemove != true || !mounted) return;
    try {
      await sessionController.removeExercise(widget.sessionId, exercise.id);
    } catch (_) {
      if (mounted) _message('Could not remove this exercise.');
    }
  }

  Future<void> _finish(WorkoutSession session) async {
    if (session.completedSets < session.totalSets) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Finish workout?'),
          content: Text(
            '${session.totalSets - session.completedSets} sets are unfinished. They will be saved as incomplete.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Keep training'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Finish workout'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    try {
      await sessionController.completeSession();
      if (mounted) context.go('/home');
    } catch (_) {
      if (mounted) _message('Could not finish the workout.');
    }
  }

  Future<void> _deleteSession() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete workout session?'),
        content: const Text(
          'This permanently deletes the session and its sets.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await sessionController.deleteSession();
      if (mounted) context.go('/home');
    } catch (_) {
      if (mounted) _message('Could not delete this session.');
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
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
        if (session == null || session.id != widget.sessionId) {
          return Scaffold(
            appBar: AppBar(title: const Text('Workout session')),
            body: Center(
              child: Text(sessionController.error ?? 'Session not found.'),
            ),
          );
        }
        final editable = session.isInProgress;
        final timerVisible =
            session.restStartedAt != null && session.restDurationSeconds > 0;
        return Scaffold(
          appBar: AppBar(
            title: Text(session.workoutName),
            actions: [
              IconButton(
                tooltip: 'Delete workout session',
                onPressed: _deleteSession,
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          body: Stack(
            children: [
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: Column(
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '${session.completedSets} / ${session.totalSets} sets completed',
                          ),
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: session.totalSets == 0
                              ? 0
                              : session.completedSets / session.totalSets,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SessionExercisesListing(
                      exercises: session.exercises,
                      onOpen: (exercise) => context.push(
                        '/sessions/${session.id}/exercises/${exercise.id}',
                      ),
                      onReplace: (exercise) => context.push(
                        '/sessions/${session.id}/add-exercise?replaceId=${exercise.id}',
                      ),
                      onRemove: _removeExercise,
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        16,
                        8,
                        16,
                        timerVisible ? 88 : 16,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: editable
                                  ? () => context.push(
                                      '/sessions/${session.id}/add-exercise',
                                    )
                                  : null,
                              icon: const Icon(Icons.add),
                              label: const Text('Add exercise'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed: editable
                                  ? () => _finish(session)
                                  : null,
                              child: const Text('Finish workout'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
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
