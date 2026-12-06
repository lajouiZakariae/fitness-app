import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_database.dart';
import '../data/repositories/workout_repository.dart';
import '../models/workout.dart';
import '../state/session_controller.dart';
import '../widgets/workout_picker_listing.dart';
import '../widgets/workout_search_bar.dart';

class ChooseWorkoutScreen extends StatefulWidget {
  const ChooseWorkoutScreen({super.key});

  @override
  State<ChooseWorkoutScreen> createState() => _ChooseWorkoutScreenState();
}

class _ChooseWorkoutScreenState extends State<ChooseWorkoutScreen> {
  late final WorkoutRepository _repository;
  late Future<List<Workout>> _workouts;
  Timer? _debounce;
  String _search = '';
  bool _starting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _repository = WorkoutRepository(AppDatabase.instance);
    _workouts = _repository.getAllWorkouts();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _search = value.trim().toLowerCase());
    });
  }

  Future<void> _start(Workout workout) async {
    if (_starting) return;
    setState(() {
      _starting = true;
      _error = null;
    });
    try {
      final id = await sessionController.startSession(workout.id);
      if (mounted) context.go('/sessions/$id');
    } catch (error) {
      final active = await sessionController.getActiveSession();
      if (active != null && mounted) {
        final resume = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Workout in progress'),
            content: Text(
              'Resume ${active.workoutName} before starting another workout.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Stay here'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Resume'),
              ),
            ],
          ),
        );
        if (resume == true && mounted) context.go('/sessions/${active.id}');
      } else if (mounted) {
        setState(() {
          _error = error.toString().contains('Workout not found')
              ? 'This workout is no longer available. Refresh and try again.'
              : 'Could not start this workout.';
        });
      }
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Start a workout')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: WorkoutSearchBar(onChanged: _onSearch),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(_error!),
            ),
          Expanded(
            child: FutureBuilder<List<Workout>>(
              future: _workouts,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Could not load workouts.'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final filtered = snapshot.data!
                    .where(
                      (workout) => workout.name.toLowerCase().contains(_search),
                    )
                    .toList(growable: false);
                if (snapshot.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('No workouts yet.'),
                        TextButton(
                          onPressed: () => context.go('/library'),
                          child: const Text('Create a workout in Library'),
                        ),
                      ],
                    ),
                  );
                }
                return WorkoutPickerListing(
                  workouts: filtered,
                  enabled: !_starting,
                  onChoose: _start,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
