import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_database.dart';
import '../data/repositories/workout_repository.dart';
import '../models/session.dart';
import '../models/workout.dart';
import '../state/session_controller.dart';
import '../widgets/active_session_card.dart';
import '../widgets/workout_picker_item.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final WorkoutRepository _workoutRepository;
  WorkoutSession? _activeSession;
  List<Workout> _recentWorkouts = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _workoutRepository = WorkoutRepository(AppDatabase.instance);
    _load(initial: true);
  }

  Future<void> _load({bool initial = false}) async {
    if (!initial && mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final values = await Future.wait<Object?>([
        sessionController.getActiveSession(),
        _workoutRepository.getRecentWorkouts(),
      ]);
      final active = values[0] as WorkoutSession?;
      if (active != null) {
        await sessionController.load(active.id, force: true);
      }
      if (!mounted) return;
      setState(() {
        _activeSession = active;
        _recentWorkouts = values[1]! as List<Workout>;
        _loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Could not load your workout status.';
          _loading = false;
        });
      }
    }
  }

  Future<void> _startRecent(Workout workout) async {
    try {
      final id = await sessionController.startSession(workout.id);
      if (mounted) context.go('/sessions/$id');
    } catch (_) {
      final active = await sessionController.getActiveSession();
      if (mounted && active != null) context.go('/sessions/${active.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('GokuFit')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Welcome back',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => context.go('/choose-workout'),
              icon: const Icon(Icons.play_arrow),
              label: const Text('Start a workout'),
            ),
            if (_loading) ...[
              const SizedBox(height: 24),
              const Center(child: CircularProgressIndicator()),
            ],
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!),
              TextButton(onPressed: _load, child: const Text('Retry')),
            ],
            if (!_loading && _activeSession != null) ...[
              const SizedBox(height: 24),
              Text(
                'Workout in progress',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              ActiveSessionCard(
                session: _activeSession!,
                onResume: () => context.go('/sessions/${_activeSession!.id}'),
              ),
            ],
            if (!_loading && _recentWorkouts.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(
                'Recent workouts',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              ..._recentWorkouts.map(
                (workout) => WorkoutPickerItem(
                  workout: workout,
                  enabled: true,
                  onChoose: () => _startRecent(workout),
                ),
              ),
            ],
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => context.go('/library'),
              child: const Text('Open library'),
            ),
          ],
        ),
      ),
    );
  }
}
