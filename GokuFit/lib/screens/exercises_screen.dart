import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import '../data/app_database.dart';
import '../data/repositories/exercise_repository.dart';
import '../models/exercise.dart';
import '../models/muscle_groups.dart';
import '../widgets/exercises_listing.dart';
import 'exercise_form_screen.dart';

class ExercisesScreen extends StatefulWidget {
  const ExercisesScreen({super.key});

  @override
  State<ExercisesScreen> createState() => _ExercisesScreenState();
}

class _ExercisesScreenState extends State<ExercisesScreen> {
  late final ExerciseRepository _repository;
  late Future<List<Exercise>> _exercises;
  String? _selectedMuscle;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _repository = ExerciseRepository(AppDatabase.instance);
    _exercises = _loadExercises();
  }

  Future<List<Exercise>> _loadExercises() => _repository.getAllExercises(
        search: _search,
        targetMuscle: _selectedMuscle,
      );

  void _refresh() {
    setState(() => _exercises = _loadExercises());
  }

  Future<void> _openForm([Exercise? exercise]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ExerciseFormScreen(exercise: exercise),
      ),
    );
    if (saved == true && mounted) _refresh();
  }

  Future<void> _deleteExercise(Exercise exercise) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete exercise?'),
        content: Text('Delete “${exercise.name}”? This cannot be undone.'),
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
      await _repository.deleteExercise(exercise.id);
      if (mounted) {
        _refresh();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Exercise deleted.')),
        );
      }
    } on DatabaseException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This exercise is used in a workout and cannot be deleted.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('GokuFit · Exercises')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Column(
              children: [
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Search exercises',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (value) {
                    _search = value;
                    _refresh();
                  },
                ),
                DropdownButtonFormField<String?>(
                  initialValue: _selectedMuscle,
                  decoration: const InputDecoration(labelText: 'Target muscle'),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('All muscles'),
                    ),
                    ...muscleGroups.map(
                      (muscle) => DropdownMenuItem<String?>(
                        value: muscle,
                        child: Text(muscle),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    _selectedMuscle = value;
                    _refresh();
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Exercise>>(
              future: _exercises,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Could not load exercises: ${snapshot.error}'),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                return ExercisesListing(
                  exercises: snapshot.data!,
                  onEdit: _openForm,
                  onDelete: _deleteExercise,
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        tooltip: 'Add exercise',
        child: const Icon(Icons.add),
      ),
    );
  }
}
