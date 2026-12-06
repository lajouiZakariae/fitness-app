import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import '../data/app_database.dart';
import '../data/repositories/workout_repository.dart';
import '../models/workout.dart';
import '../widgets/workouts_listing.dart';

class WorkoutsScreen extends StatefulWidget {
  const WorkoutsScreen({super.key});

  @override
  State<WorkoutsScreen> createState() => _WorkoutsScreenState();
}

class _WorkoutsScreenState extends State<WorkoutsScreen> {
  late final WorkoutRepository _repository;
  late Future<List<Workout>> _workouts;

  @override
  void initState() {
    super.initState();
    _repository = WorkoutRepository(AppDatabase.instance);
    _workouts = _repository.getAllWorkouts();
  }

  void _refresh() {
    setState(() {
      _workouts = _repository.getAllWorkouts();
    });
  }

  Future<void> _openForm([Workout? workout]) async {
    final path = workout == null
        ? '/library/workouts/new'
        : '/library/workouts/${workout.id}';
    final saved = await context.push<bool>(path);
    if (saved == true && mounted) _refresh();
  }

  Future<void> _deleteWorkout(Workout workout) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete workout?'),
        content: Text(
          'Delete “${workout.name}”? Completed workout sessions will be kept.',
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
    if (shouldDelete != true || !mounted) return;

    try {
      await _repository.deleteWorkout(workout.id);
      if (!mounted) return;
      _refresh();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Workout deleted.')));
    } on DatabaseException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not delete the workout.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: FutureBuilder<List<Workout>>(
            future: _workouts,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Text('Could not load workouts: ${snapshot.error}'),
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              return WorkoutsListing(
                workouts: snapshot.data!,
                onOpen: _openForm,
                onDelete: _deleteWorkout,
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add),
              label: const Text('Add workout'),
            ),
          ),
        ),
      ],
    );
  }
}
