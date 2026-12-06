import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import '../data/app_database.dart';
import '../data/repositories/exercise_repository.dart';
import '../models/exercise.dart';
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
  String _search = '';
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _repository = ExerciseRepository(AppDatabase.instance);
    _exercises = _loadExercises();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    super.dispose();
  }

  Future<List<Exercise>> _loadExercises() =>
      _repository.getAllExercises(search: _search);

  void _refresh() {
    setState(() {
      _exercises = _loadExercises();
    });
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      _search = value;
      _refresh();
    });
  }

  Future<void> _openForm([Exercise? exercise]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => ExerciseFormScreen(exercise: exercise)),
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
      if (!mounted) return;
      _refresh();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Exercise deleted.')));
    } on DatabaseException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'This exercise is used in a workout and cannot be deleted.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: TextField(
            decoration: const InputDecoration(
              labelText: 'Search exercises',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: _onSearchChanged,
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
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add),
              label: const Text('Add exercise'),
            ),
          ),
        ),
      ],
    );
  }
}
