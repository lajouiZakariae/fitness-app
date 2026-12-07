import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_database.dart';
import '../data/repositories/exercise_repository.dart';
import '../data/repositories/workout_repository.dart';
import '../models/exercise.dart';
import '../models/workout.dart';
import '../widgets/workout_exercise_picker.dart';

class WorkoutFormScreen extends StatefulWidget {
  const WorkoutFormScreen({this.workoutId, super.key});

  final int? workoutId;

  @override
  State<WorkoutFormScreen> createState() => _WorkoutFormScreenState();
}

class _WorkoutFormScreenState extends State<WorkoutFormScreen> {
  final _nameController = TextEditingController();
  late final ExerciseRepository _exerciseRepository;
  late final WorkoutRepository _workoutRepository;
  List<Exercise> _availableExercises = [];
  final List<_WorkoutExerciseDraft> _items = [];
  bool _loading = true;
  bool _saving = false;
  String? _loadError;
  String? _error;

  bool get _isEditing => widget.workoutId != null;

  @override
  void initState() {
    super.initState();
    _exerciseRepository = ExerciseRepository(AppDatabase.instance);
    _workoutRepository = WorkoutRepository(AppDatabase.instance);
    _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    for (final item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final exercises = await _exerciseRepository.getAllExercises();
      Workout? workout;
      List<WorkoutExercise> workoutExercises = [];
      if (widget.workoutId != null) {
        workout = await _workoutRepository.getWorkout(widget.workoutId!);
        if (workout == null) {
          throw StateError('Workout not found.');
        }
        workoutExercises = await _workoutRepository.getWorkoutExercises(
          widget.workoutId!,
        );
      }

      if (!mounted) return;
      setState(() {
        _availableExercises = exercises;
        _nameController.text = workout?.name ?? '';
        _items
          ..clear()
          ..addAll(workoutExercises.map(_WorkoutExerciseDraft.fromWorkout));
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error is StateError
            ? error.message
            : 'Could not load workout data.';
        _loading = false;
      });
    }
  }

  void _addExercise(Exercise exercise) {
    setState(() => _items.add(_WorkoutExerciseDraft.fromExercise(exercise)));
  }

  void _moveExercise(int index, int direction) {
    final targetIndex = index + direction;
    if (targetIndex < 0 || targetIndex >= _items.length) return;
    setState(() {
      final item = _items.removeAt(index);
      _items.insert(targetIndex, item);
    });
  }

  void _removeExercise(int index) {
    setState(() {
      _items.removeAt(index).dispose();
    });
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Enter a workout name.');
      return;
    }
    if (_items.isEmpty) {
      setState(() => _error = 'Add at least one exercise.');
      return;
    }

    final workoutExercises = <WorkoutExercise>[];
    for (final item in _items) {
      final sets = int.tryParse(item.sets.text);
      final reps = int.tryParse(item.reps.text);
      final rest = int.tryParse(item.restSeconds.text);
      if (sets == null ||
          sets < 1 ||
          reps == null ||
          reps < 1 ||
          rest == null ||
          rest < 0) {
        setState(
          () => _error = 'Sets and reps must be whole numbers greater than zero. Rest must be zero or more seconds.',
        );
        return;
      }
      workoutExercises.add(
        WorkoutExercise(
          id: 0,
          exerciseId: item.exercise.id,
          name: item.exercise.name,
          muscle: item.exercise.muscle,
          position: workoutExercises.length,
          sets: sets,
          reps: reps,
          restSeconds: rest,
        ),
      );
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _workoutRepository.saveWorkout(
        id: widget.workoutId,
        name: name,
        exercises: workoutExercises,
      );
      if (mounted) context.pop(true);
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not save the workout.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit workout' : 'New workout')),
      bottomNavigationBar: !_loading && _loadError == null
          ? SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _saving ? null : () => context.pop(),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: _saving ? null : _save,
                        child: Text(
                          _saving
                              ? 'Saving…'
                              : _isEditing
                              ? 'Save changes'
                              : 'Create workout',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
          ? Center(child: Text(_loadError!))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                TextField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Workout name',
                    hintText: 'e.g. Upper body',
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Exercises in workout (${_items.length})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (_items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Add at least one exercise below.'),
                  ),
                ..._items.asMap().entries.map(
                  (entry) => _buildDraftCard(entry.key, entry.value),
                ),
                const SizedBox(height: 16),
                Text(
                  'Add exercise',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                WorkoutExercisePicker(
                  exercises: _availableExercises,
                  onAdd: _addExercise,
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
    );
  }

  Widget _buildDraftCard(int index, _WorkoutExerciseDraft item) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.exercise.name),
                      Text(item.exercise.muscle),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Move exercise up',
                  onPressed: index == 0 ? null : () => _moveExercise(index, -1),
                  icon: const Icon(Icons.arrow_upward),
                ),
                IconButton(
                  tooltip: 'Move exercise down',
                  onPressed: index == _items.length - 1
                      ? null
                      : () => _moveExercise(index, 1),
                  icon: const Icon(Icons.arrow_downward),
                ),
                IconButton(
                  tooltip: 'Remove exercise',
                  onPressed: () => _removeExercise(index),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            Row(
              children: [
                _numberField('Sets', item.sets),
                const SizedBox(width: 8),
                _numberField('Reps', item.reps),
                const SizedBox(width: 8),
                _numberField('Rest (sec)', item.restSeconds),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _numberField(String label, TextEditingController controller) {
    return Expanded(
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}

class _WorkoutExerciseDraft {
  _WorkoutExerciseDraft({
    required this.exercise,
    String sets = '3',
    String reps = '10',
    String restSeconds = '90',
  }) : sets = TextEditingController(text: sets),
       reps = TextEditingController(text: reps),
       restSeconds = TextEditingController(text: restSeconds);

  final Exercise exercise;
  final TextEditingController sets;
  final TextEditingController reps;
  final TextEditingController restSeconds;

  factory _WorkoutExerciseDraft.fromExercise(Exercise exercise) =>
      _WorkoutExerciseDraft(exercise: exercise);

  factory _WorkoutExerciseDraft.fromWorkout(WorkoutExercise item) =>
      _WorkoutExerciseDraft(
        exercise: Exercise(
          id: item.exerciseId,
          name: item.name,
          muscle: item.muscle,
        ),
        sets: item.sets.toString(),
        reps: item.reps.toString(),
        restSeconds: item.restSeconds.toString(),
      );

  void dispose() {
    sets.dispose();
    reps.dispose();
    restSeconds.dispose();
  }
}
