import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'screens/add_session_exercise_screen.dart';
import 'screens/choose_workout_screen.dart';
import 'screens/completed_sessions_screen.dart';
import 'screens/home_screen.dart';
import 'screens/library_screen.dart';
import 'screens/session_exercise_details_screen.dart';
import 'screens/session_screen.dart';
import 'screens/workout_form_screen.dart';
import 'state/session_controller.dart';

final appRouter = GoRouter(
  initialLocation: '/home',
  routes: [
    GoRoute(path: '/', redirect: (context, state) => '/home'),
    ShellRoute(
      builder: (context, state, child) =>
          _AppShell(location: state.uri.path, child: child),
      routes: [
        GoRoute(
          path: '/home',
          name: 'home',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/choose-workout',
          name: 'choose-workout',
          builder: (context, state) => const ChooseWorkoutScreen(),
        ),
        GoRoute(
          path: '/sessions',
          name: 'completed-sessions',
          builder: (context, state) => const CompletedSessionsScreen(),
        ),
        GoRoute(
          path: '/sessions/:sessionId',
          name: 'session',
          builder: (context, state) => SessionScreen(
            sessionId:
                int.tryParse(state.pathParameters['sessionId'] ?? '') ?? 0,
          ),
        ),
        GoRoute(
          path: '/sessions/:sessionId/add-exercise',
          name: 'add-session-exercise',
          builder: (context, state) => AddSessionExerciseScreen(
            sessionId:
                int.tryParse(state.pathParameters['sessionId'] ?? '') ?? 0,
            replaceSessionExerciseId: int.tryParse(
              state.uri.queryParameters['replaceId'] ?? '',
            ),
          ),
        ),
        GoRoute(
          path: '/sessions/:sessionId/exercises/:sessionExerciseId',
          name: 'session-exercise-details',
          builder: (context, state) => SessionExerciseDetailsScreen(
            sessionId:
                int.tryParse(state.pathParameters['sessionId'] ?? '') ?? 0,
            sessionExerciseId:
                int.tryParse(state.pathParameters['sessionExerciseId'] ?? '') ??
                0,
          ),
        ),
        GoRoute(
          path: '/library',
          name: 'library',
          builder: (context, state) => const LibraryScreen(),
        ),
        GoRoute(
          path: '/library/workouts/new',
          builder: (context, state) => const WorkoutFormScreen(),
        ),
        GoRoute(
          path: '/library/workouts/:workoutId',
          builder: (context, state) {
            final id = int.tryParse(state.pathParameters['workoutId'] ?? '');
            return WorkoutFormScreen(workoutId: id);
          },
        ),
      ],
    ),
  ],
);

class _AppShell extends StatefulWidget {
  const _AppShell({required this.child, required this.location});

  final Widget child;
  final String location;

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  @override
  void initState() {
    super.initState();
    sessionController.addListener(_syncKeepAwake);
    _syncKeepAwake();
  }

  @override
  void didUpdateWidget(covariant _AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.location != widget.location) _syncKeepAwake();
  }

  @override
  void dispose() {
    sessionController.removeListener(_syncKeepAwake);
    unawaited(WakelockPlus.disable());
    super.dispose();
  }

  void _syncKeepAwake() {
    final segments = widget.location.split('/');
    final isSessionRoute =
        segments.length >= 3 &&
        segments[1] == 'sessions' &&
        int.tryParse(segments[2]) != null;
    unawaited(
      WakelockPlus.toggle(
        enable:
            isSessionRoute && sessionController.session?.isInProgress == true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final location = widget.location;
    final selectedIndex = location.startsWith('/choose-workout')
        ? 1
        : location == '/sessions' || location.startsWith('/sessions/')
        ? 2
        : location.startsWith('/library')
        ? 3
        : 0;

    return Scaffold(
      body: widget.child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.play_circle_outline),
            selectedIcon: Icon(Icons.play_circle_fill),
            label: 'Start',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            selectedIcon: Icon(Icons.history),
            label: 'Sessions',
          ),
          NavigationDestination(
            icon: Icon(Icons.collections_bookmark_outlined),
            selectedIcon: Icon(Icons.collections_bookmark),
            label: 'Library',
          ),
        ],
        onDestinationSelected: (index) {
          const locations = [
            '/home',
            '/choose-workout',
            '/sessions',
            '/library',
          ];
          context.go(locations[index]);
        },
      ),
    );
  }
}
